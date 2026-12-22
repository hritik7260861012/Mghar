import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { logger } from 'firebase-functions';
import { onCall } from 'firebase-functions/v2/https';
import {
  REGION,
  enforceRateLimit,
  requireAdmin,
  sendPushToEntries,
  writeAudit,
} from './helpers';
import { asRecord, requireString } from './validation';

const BROADCAST_LIMIT = { windowSeconds: 3600, max: 30 };
const MAX_RECIPIENTS = 5000;

/**
 * Sends an administrative announcement to active users. Each recipient gets a
 * private in-app notification; registered devices also receive an FCM push.
 * Payloads contain ids/routes only, never private account details.
 */
export const broadcastNotification = onCall(
  { region: REGION, timeoutSeconds: 120 },
  async (request) => {
    const adminUid = requireAdmin(request);
    await enforceRateLimit(adminUid, 'admin_broadcast', BROADCAST_LIMIT);

    const data = asRecord(request.data);
    const title = requireString(data.title, 'title', 3, 100);
    const body = requireString(data.body, 'body', 3, 500);

    const db = getFirestore();
    const users = await db
      .collection('users')
      .where('accountStatus', '==', 'active')
      .limit(MAX_RECIPIENTS)
      .get();

    let batch = db.batch();
    let pending = 0;
    let recipients = 0;
    for (const user of users.docs) {
      const notificationRef = user.ref.collection('notifications').doc();
      batch.set(notificationRef, {
        title,
        body,
        type: 'system',
        isRead: false,
        createdAt: FieldValue.serverTimestamp(),
        data: { type: 'system', route: '/notifications' },
      });
      pending += 1;
      recipients += 1;
      if (pending === 400) {
        await batch.commit();
        batch = db.batch();
        pending = 0;
      }
    }
    if (pending > 0) await batch.commit();

    let delivered = 0;
    let failed = 0;
    try {
      const devices = await db.collectionGroup('devices').get();
      const entries = devices.docs
        .map((doc) => {
          const token = doc.data().token;
          return {
            token: typeof token === 'string' ? token : '',
            ref: doc.ref,
          };
        })
        .filter((entry) => entry.token.length >= 20);
      const result = await sendPushToEntries(entries, {
        title,
        body,
        data: { type: 'system', route: '/notifications' },
      });
      delivered = result.delivered;
      failed = result.failed;
    } catch (error) {
      logger.warn('Broadcast push delivery failed (non-fatal)', error);
    }

    await writeAudit({
      actorUid: adminUid,
      action: 'notification.broadcast',
      targetType: 'broadcast',
      targetId: 'active_users',
      summary: `Broadcast "${title}" queued for ${recipients} users (${delivered} push delivered, ${failed} failed).`,
    });

    return { recipients, delivered, failed };
  },
);
