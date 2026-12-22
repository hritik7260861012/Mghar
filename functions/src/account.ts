import { getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import {
  REGION,
  deleteAuthUser,
  deleteStoragePrefix,
  enforceRateLimit,
  requireSignedIn,
  writeAudit,
} from './helpers';

const ACCOUNT_DELETE_LIMIT = { windowSeconds: 3600, max: 5 };
const RECENT_SIGN_IN_WINDOW_SECONDS = 10 * 60;

/**
 * Self-service account deletion. Requires a recent sign-in (10 minutes),
 * removes the private account tree, public profile, verification record,
 * owned listings and their media, then deletes the Firebase Auth user.
 */
export const deleteMyAccount = onCall({ region: REGION }, async (request) => {
  const uid = requireSignedIn(request);
  const authTime = request.auth?.token.auth_time;
  if (
    typeof authTime !== 'number' ||
    Date.now() / 1000 - authTime > RECENT_SIGN_IN_WINDOW_SECONDS
  ) {
    throw new HttpsError(
      'failed-precondition',
      'Please sign in again before deleting your account.',
      { reason: 'requires-recent-login' },
    );
  }
  await enforceRateLimit(uid, 'account_delete', ACCOUNT_DELETE_LIMIT);

  const db = getFirestore();

  const ownedProperties = await db
    .collection('properties')
    .where('ownerId', '==', uid)
    .get();
  for (const doc of ownedProperties.docs) {
    await deleteStoragePrefix(`properties/${doc.id}/`);
    await doc.ref.delete();
  }

  await deleteStoragePrefix(`users/${uid}/`);
  await deleteStoragePrefix(`verification_documents/${uid}/`);

  // Removes users/{uid} plus favorites, notifications and devices subcollections.
  await db.recursiveDelete(db.collection('users').doc(uid));
  await db.collection('public_profiles').doc(uid).delete();
  await db.collection('owner_verifications').doc(uid).delete();

  const rateLimits = await db
    .collection('rate_limits')
    .where('uid', '==', uid)
    .get();
  if (!rateLimits.empty) {
    const batch = db.batch();
    for (const doc of rateLimits.docs) batch.delete(doc.ref);
    await batch.commit();
  }

  await deleteAuthUser(uid);

  await writeAudit({
    actorUid: uid,
    action: 'account.delete',
    targetType: 'user',
    targetId: uid,
    summary: 'Account deleted through the self-service deletion workflow.',
  });

  return { deleted: true };
});
