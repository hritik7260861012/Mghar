import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { getStorage } from 'firebase-admin/storage';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import {
  REGION,
  deleteStorageFile,
  enforceRateLimit,
  notifyUser,
  requireAdmin,
  requireOwner,
  writeAudit,
} from './helpers';
import {
  asRecord,
  optionalString,
  requireStringList,
  trimmedString,
} from './validation';

const VERIFICATION_SUBMIT_LIMIT = { windowSeconds: 3600, max: 10 };
const ADMIN_ACTION_LIMIT = { windowSeconds: 3600, max: 600 };

function isValidDocumentPath(path: string, uid: string): boolean {
  const prefix = `verification_documents/${uid}/`;
  if (!path.startsWith(prefix)) return false;
  const fileName = path.slice(prefix.length);
  if (fileName.length === 0 || fileName.length > 120) return false;
  if (fileName === '.' || fileName === '..') return false;
  return /^[A-Za-z0-9._-]+$/.test(fileName);
}

/**
 * Submits (or resubmits) the signed-in owner's private verification record.
 * Documents must already exist under the caller's own private Storage folder.
 */
export const submitOwnerVerification = onCall(
  { region: REGION },
  async (request) => {
    const uid = await requireOwner(request);
    await enforceRateLimit(uid, 'verification_submit', VERIFICATION_SUBMIT_LIMIT);

    const data = asRecord(request.data);
    const paths = requireStringList(
      data.documentPaths,
      'documentPaths',
      1,
      5,
      300,
    );
    for (const path of paths) {
      if (!isValidDocumentPath(path, uid)) {
        throw new HttpsError('invalid-argument', 'documentPaths is invalid.');
      }
    }

    const bucket = getStorage().bucket();
    const exists = await Promise.all(
      paths.map((path) => bucket.file(path).exists()),
    );
    if (exists.some(([present]) => !present)) {
      throw new HttpsError(
        'invalid-argument',
        'One or more verification documents could not be found.',
      );
    }

    const db = getFirestore();
    const ref = db.collection('owner_verifications').doc(uid);
    let previousPaths: string[] = [];

    await db.runTransaction(async (transaction) => {
      const snapshot = await transaction.get(ref);
      if (snapshot.exists) {
        const current = snapshot.data() ?? {};
        if (current.status === 'pending') {
          throw new HttpsError(
            'failed-precondition',
            'Your verification is already under review.',
          );
        }
        if (current.status === 'approved') {
          throw new HttpsError(
            'failed-precondition',
            'Your owner verification is already approved.',
          );
        }
        const stored = current.documentPaths;
        if (Array.isArray(stored)) {
          previousPaths = stored.filter(
            (item): item is string => typeof item === 'string',
          );
        }
      }
      transaction.set(ref, {
        status: 'pending',
        documentPaths: paths,
        submittedAt: FieldValue.serverTimestamp(),
        reviewedAt: null,
        reviewerUid: null,
        reviewNotes: null,
        updatedAt: FieldValue.serverTimestamp(),
      });
    });

    const removed = previousPaths.filter((path) => !paths.includes(path));
    await Promise.all(removed.map((path) => deleteStorageFile(path)));

    await notifyUser(uid, {
      title: 'Verification submitted',
      body: 'Our team will review your owner verification documents.',
      type: 'verification',
      data: { route: '/owner/verification' },
    });

    return { status: 'pending' };
  },
);

/**
 * Approves or rejects a pending owner verification and keeps the public
 * verification badge and owned listings in sync.
 */
export const reviewOwnerVerification = onCall(
  { region: REGION },
  async (request) => {
    const adminUid = requireAdmin(request);
    await enforceRateLimit(adminUid, 'admin_action', ADMIN_ACTION_LIMIT);

    const data = asRecord(request.data);
    const targetUid = trimmedString(data.uid);
    if (!/^[A-Za-z0-9_-]{1,128}$/.test(targetUid)) {
      throw new HttpsError('invalid-argument', 'uid is invalid.');
    }
    const decision = trimmedString(data.decision);
    if (decision !== 'approve' && decision !== 'reject') {
      throw new HttpsError('invalid-argument', 'decision must be approve or reject.');
    }
    const notes = optionalString(data.notes, 'notes', 500);
    if (decision === 'reject' && (notes === null || notes.length < 3)) {
      throw new HttpsError(
        'invalid-argument',
        'A short reason is required when rejecting verification.',
      );
    }

    const db = getFirestore();
    const ref = db.collection('owner_verifications').doc(targetUid);
    const approved = decision === 'approve';

    await db.runTransaction(async (transaction) => {
      const snapshot = await transaction.get(ref);
      if (!snapshot.exists) {
        throw new HttpsError('not-found', 'Verification record not found.');
      }
      if (snapshot.data()?.status !== 'pending') {
        throw new HttpsError(
          'failed-precondition',
          'Only pending verifications can be reviewed.',
        );
      }
      transaction.update(ref, {
        status: approved ? 'approved' : 'rejected',
        reviewerUid: adminUid,
        reviewNotes: notes,
        reviewedAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
      });
    });

    await db.collection('public_profiles').doc(targetUid).set(
      {
        isOwnerVerified: approved,
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true },
    );

    const ownedProperties = await db
      .collection('properties')
      .where('ownerId', '==', targetUid)
      .get();
    if (!ownedProperties.empty) {
      let batch = db.batch();
      let pending = 0;
      for (const doc of ownedProperties.docs) {
        batch.update(doc.ref, {
          ownerVerified: approved,
          updatedAt: FieldValue.serverTimestamp(),
        });
        pending += 1;
        if (pending === 400) {
          await batch.commit();
          batch = db.batch();
          pending = 0;
        }
      }
      if (pending > 0) await batch.commit();
    }

    await writeAudit({
      actorUid: adminUid,
      action: approved ? 'verification.approve' : 'verification.reject',
      targetType: 'owner_verification',
      targetId: targetUid,
      summary: approved
        ? `Approved owner verification for ${targetUid}.`
        : `Rejected owner verification for ${targetUid}.`,
    });

    await notifyUser(targetUid, {
      title: approved
        ? 'Owner verification approved'
        : 'Owner verification needs attention',
      body: approved
        ? 'Your owner verification is approved. Your listings now show the verified owner badge.'
        : notes
          ? `Your owner verification was rejected. Notes: ${notes}`
          : 'Your owner verification was rejected. You can resubmit updated documents.',
      type: 'verification',
      data: { route: '/owner/verification' },
    });

    return { uid: targetUid, status: approved ? 'approved' : 'rejected' };
  },
);
