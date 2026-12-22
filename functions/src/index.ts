/**
 * MGARH trusted backend (Phase 2).
 *
 * The Flutter client can never grant itself the `admin` custom claim, edit
 * server-managed listing fields, review its own verification or delete another
 * account. Sensitive workflows run through these callables, are rate limited
 * and write to `admin_audit_logs`, which clients cannot write.
 *
 * Deployment and bootstrap steps are documented in docs/FIREBASE_SETUP.md.
 */
import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { onCall } from 'firebase-functions/v2/https';
import { onDocumentWritten } from 'firebase-functions/v2/firestore';
import {
  REGION,
  requireAdmin,
  requireSignedIn,
  writeAudit,
} from './helpers';

export {
  saveProperty,
  deleteProperty,
  moderateProperty,
} from './properties';
export {
  submitOwnerVerification,
  reviewOwnerVerification,
} from './verifications';
export { deleteMyAccount } from './account';
export { broadcastNotification } from './notifications';

initializeApp();

/**
 * Grants or revokes the `admin` claim for another account.
 *
 * Safety rules:
 *  - Caller must already hold the admin claim.
 *  - An administrator cannot revoke their own claim (prevents lockout).
 *  - Existing custom claims are preserved; only `admin` is touched.
 */
export const setAdminClaim = onCall({ region: REGION }, async (request) => {
  const actorUid = requireAdmin(request);
  const targetUid =
    typeof request.data?.uid === 'string' ? request.data.uid.trim() : '';
  const isAdmin = request.data?.isAdmin === true;

  if (!targetUid) {
    throw new (await import('firebase-functions/v2/https')).HttpsError(
      'invalid-argument',
      'A target uid is required.',
    );
  }
  if (targetUid === actorUid && !isAdmin) {
    const { HttpsError } = await import('firebase-functions/v2/https');
    throw new HttpsError(
      'failed-precondition',
      'Administrators cannot revoke their own claim. Ask another administrator.',
    );
  }

  const target = await getAuth().getUser(targetUid);
  const claims = { ...(target.customClaims ?? {}) };
  if (isAdmin) {
    claims.admin = true;
  } else {
    delete claims.admin;
  }
  await getAuth().setCustomUserClaims(targetUid, claims);

  await writeAudit({
    actorUid,
    action: isAdmin ? 'admin.grant' : 'admin.revoke',
    targetType: 'user',
    targetId: targetUid,
    summary: isAdmin
      ? `Granted admin claim to ${target.email ?? targetUid}`
      : `Revoked admin claim from ${target.email ?? targetUid}`,
  });

  return { uid: targetUid, admin: isAdmin };
});

/**
 * One-time bootstrap for the very first administrator.
 *
 * Enabled only when the MGARH_BOOTSTRAP_ADMIN_EMAIL environment variable (or
 * secret) matches the caller's verified email, and only once: the marker
 * document `admin_settings/bootstrap` is created atomically. After it exists
 * every later call fails.
 */
export const bootstrapFirstAdmin = onCall({ region: REGION }, async (request) => {
  const uid = requireSignedIn(request);
  const email = request.auth?.token.email;
  const expected = process.env.MGARH_BOOTSTRAP_ADMIN_EMAIL?.trim().toLowerCase();

  if (!expected) {
    const { HttpsError } = await import('firebase-functions/v2/https');
    throw new HttpsError(
      'failed-precondition',
      'Bootstrap is disabled: MGARH_BOOTSTRAP_ADMIN_EMAIL is not configured.',
    );
  }
  if (!email || request.auth?.token.email_verified !== true) {
    const { HttpsError } = await import('firebase-functions/v2/https');
    throw new HttpsError('permission-denied', 'A verified email address is required.');
  }
  if (email.toLowerCase() !== expected) {
    const { HttpsError } = await import('firebase-functions/v2/https');
    throw new HttpsError(
      'permission-denied',
      'This account is not the configured bootstrap administrator.',
    );
  }

  const marker = getFirestore().doc('admin_settings/bootstrap');
  try {
    await marker.create({
      bootstrapUid: uid,
      bootstrapEmail: email,
      completedAt: FieldValue.serverTimestamp(),
    });
  } catch {
    const { HttpsError } = await import('firebase-functions/v2/https');
    throw new HttpsError('already-exists', 'Bootstrap has already been completed.');
  }

  const user = await getAuth().getUser(uid);
  const claims = { ...(user.customClaims ?? {}), admin: true };
  await getAuth().setCustomUserClaims(uid, claims);

  await writeAudit({
    actorUid: uid,
    action: 'admin.bootstrap',
    targetType: 'user',
    targetId: uid,
    summary: 'First administrator bootstrapped through the one-time bootstrap function.',
  });

  return { uid, admin: true };
});

/**
 * Audit trail for trusted settings changes. This trigger runs with admin
 * privileges; clients have read-only access to `admin_settings`.
 */
export const auditAdminSettingsWrite = onDocumentWritten(
  { region: REGION, document: 'admin_settings/{settingId}' },
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    const settingId = event.params.settingId;

    const actorUid =
      (after?.updatedBy as string | undefined) ??
      (before?.updatedBy as string | undefined) ??
      'system';

    await writeAudit({
      actorUid,
      action: event.data?.before.exists
        ? 'admin_settings.update'
        : 'admin_settings.create',
      targetType: 'admin_settings',
      targetId: settingId,
      summary: `Settings document ${settingId} written by ${actorUid}.`,
    });
  },
);
