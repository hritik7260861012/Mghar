import { getAuth } from 'firebase-admin/auth';
import {
  FieldValue,
  Timestamp,
  getFirestore,
  type DocumentReference,
} from 'firebase-admin/firestore';
import { getMessaging } from 'firebase-admin/messaging';
import { getStorage } from 'firebase-admin/storage';
import { logger } from 'firebase-functions';
import { HttpsError, type CallableRequest } from 'firebase-functions/v2/https';

export const REGION = 'asia-south1';
export const AUDIT_COLLECTION = 'admin_audit_logs';
export const RATE_LIMITS_COLLECTION = 'rate_limits';

export interface RateLimitConfig {
  windowSeconds: number;
  max: number;
}

export interface PushPayload {
  title: string;
  body: string;
  data?: Record<string, string>;
}

export function requireSignedIn(request: CallableRequest): string {
  if (!request.auth?.uid) {
    throw new HttpsError('unauthenticated', 'Sign in before calling this function.');
  }
  return request.auth.uid;
}

export function requireAdmin(request: CallableRequest): string {
  const uid = requireSignedIn(request);
  if (request.auth?.token.admin !== true) {
    throw new HttpsError('permission-denied', 'Administrator claim required.');
  }
  return uid;
}

/**
 * Confirms the caller's private profile exists and is active. Every write
 * callable re-checks the stored status so a suspended account cannot keep
 * using an old ID token.
 */
export async function requireActiveUser(
  request: CallableRequest,
): Promise<{ uid: string; profile: Record<string, unknown> }> {
  const uid = requireSignedIn(request);
  const snapshot = await getFirestore().collection('users').doc(uid).get();
  if (!snapshot.exists) {
    throw new HttpsError('permission-denied', 'Account profile is missing.');
  }
  const profile = snapshot.data() ?? {};
  if (profile.accountStatus !== 'active') {
    throw new HttpsError('permission-denied', 'Account is not active.');
  }
  return { uid, profile };
}

export async function requireOwner(request: CallableRequest): Promise<string> {
  const { uid, profile } = await requireActiveUser(request);
  if (profile.role !== 'owner') {
    throw new HttpsError('permission-denied', 'Owner account required.');
  }
  return uid;
}

export async function writeAudit(entry: {
  actorUid: string;
  action: string;
  targetType: string;
  targetId: string;
  summary: string;
}): Promise<void> {
  await getFirestore().collection(AUDIT_COLLECTION).add({
    ...entry,
    createdAt: FieldValue.serverTimestamp(),
  });
}

/**
 * Fixed-window rate limiter backed by Firestore transactions. Clients cannot
 * read or write `rate_limits`; see firestore.rules.
 */
export async function enforceRateLimit(
  uid: string,
  action: string,
  config: RateLimitConfig,
): Promise<void> {
  const db = getFirestore();
  const ref = db.collection(RATE_LIMITS_COLLECTION).doc(`${action}_${uid}`);
  const windowMs = config.windowSeconds * 1000;

  await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    const now = Date.now();
    const data = snapshot.data();
    const windowStart = data?.windowStart;
    const startedAt =
      windowStart instanceof Timestamp ? windowStart.toMillis() : 0;
    const count = typeof data?.count === 'number' ? data.count : 0;

    if (!snapshot.exists || now - startedAt >= windowMs) {
      transaction.set(ref, {
        uid,
        action,
        count: 1,
        windowStart: Timestamp.fromMillis(now),
        updatedAt: FieldValue.serverTimestamp(),
      });
      return;
    }
    if (count >= config.max) {
      throw new HttpsError(
        'resource-exhausted',
        'Too many requests. Please wait and try again.',
      );
    }
    transaction.update(ref, {
      count: count + 1,
      updatedAt: FieldValue.serverTimestamp(),
    });
  });
}

/** Best-effort recursive delete for a Storage prefix. */
export async function deleteStoragePrefix(prefix: string): Promise<void> {
  try {
    await getStorage().bucket().deleteFiles({ prefix, force: true });
  } catch (error) {
    logger.warn(`Storage cleanup failed for prefix ${prefix}`, error);
  }
}

/** Best-effort deletion of a single Storage object. */
export async function deleteStorageFile(path: string): Promise<void> {
  try {
    await getStorage().bucket().file(path).delete({ ignoreNotFound: true });
  } catch (error) {
    logger.warn(`Storage cleanup failed for ${path}`, error);
  }
}

function isInvalidTokenCode(code: string): boolean {
  return (
    code === 'messaging/registration-token-not-registered' ||
    code === 'messaging/invalid-registration-token' ||
    code === 'messaging/invalid-argument'
  );
}

interface TokenEntry {
  token: string;
  ref?: DocumentReference;
}

/**
 * Sends an FCM notification to device tokens in chunks of 500 and removes
 * device documents whose tokens are no longer registered.
 */
export async function sendPushToEntries(
  entries: TokenEntry[],
  payload: PushPayload,
): Promise<{ delivered: number; failed: number }> {
  if (entries.length === 0) return { delivered: 0, failed: 0 };
  const messaging = getMessaging();
  let delivered = 0;
  let failed = 0;
  const invalidRefs: DocumentReference[] = [];

  for (let index = 0; index < entries.length; index += 500) {
    const chunk = entries.slice(index, index + 500);
    const response = await messaging.sendEachForMulticast({
      tokens: chunk.map((entry) => entry.token),
      notification: { title: payload.title, body: payload.body },
      data: { ...(payload.data ?? {}) },
      android: { priority: 'high' },
    });
    response.responses.forEach((result, position) => {
      if (result.success) {
        delivered += 1;
        return;
      }
      failed += 1;
      const code = result.error?.code ?? '';
      const ref = chunk[position].ref;
      if (ref && isInvalidTokenCode(code)) invalidRefs.push(ref);
    });
  }

  if (invalidRefs.length > 0) {
    const batch = getFirestore().batch();
    for (const ref of invalidRefs) batch.delete(ref);
    await batch.commit();
  }
  return { delivered, failed };
}

/**
 * Writes a private in-app notification and attempts push delivery. Push
 * failures are logged but never roll back the workflow that triggered them.
 */
export async function notifyUser(
  uid: string,
  notification: {
    title: string;
    body: string;
    type: string;
    data?: Record<string, string>;
  },
): Promise<void> {
  const db = getFirestore();
  const data = notification.data ?? {};
  try {
    await db
      .collection('users')
      .doc(uid)
      .collection('notifications')
      .add({
        title: notification.title,
        body: notification.body,
        type: notification.type,
        isRead: false,
        createdAt: FieldValue.serverTimestamp(),
        data,
      });
  } catch (error) {
    logger.error('Failed to write in-app notification', error);
  }

  try {
    const devices = await db
      .collection('users')
      .doc(uid)
      .collection('devices')
      .get();
    const entries: TokenEntry[] = devices.docs
      .map((doc) => {
        const token = doc.data().token;
        return {
          token: typeof token === 'string' ? token : '',
          ref: doc.ref,
        };
      })
      .filter((entry) => entry.token.length >= 20);
    await sendPushToEntries(entries, {
      title: notification.title,
      body: notification.body,
      data: { type: notification.type, ...data },
    });
  } catch (error) {
    logger.warn('Push delivery failed (non-fatal)', error);
  }
}

/** Deletes the Firebase Auth account, ignoring an already-deleted user. */
export async function deleteAuthUser(uid: string): Promise<void> {
  try {
    await getAuth().deleteUser(uid);
  } catch (error) {
    const code = (error as { code?: string }).code;
    if (code !== 'auth/user-not-found') throw error;
  }
}
