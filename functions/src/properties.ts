import { FieldValue, Timestamp, getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import {
  REGION,
  deleteStoragePrefix,
  enforceRateLimit,
  notifyUser,
  requireAdmin,
  requireOwner,
  writeAudit,
} from './helpers';
import {
  asRecord,
  optionalString,
  requireId,
  requireInt,
  requireOneOf,
  requireString,
  trimmedString,
} from './validation';

const CATEGORIES = ['room', 'pg', 'flat', 'hostel'] as const;
const FURNISHING = ['unfurnished', 'semiFurnished', 'furnished'] as const;
const MAX_IMAGES = 8;

const PROPERTY_WRITE_LIMIT = { windowSeconds: 3600, max: 60 };
const ADMIN_ACTION_LIMIT = { windowSeconds: 3600, max: 600 };

interface ParsedProperty {
  title: string;
  description: string;
  category: string;
  city: string;
  state: string;
  locality: string;
  addressLine: string | null;
  landmark: string | null;
  pinCode: string | null;
  latitude: number | null;
  longitude: number | null;
  monthlyRent: number;
  deposit: number;
  furnishing: string;
  imageUrls: string[];
  availableFrom: Timestamp | null;
}

function optionalCoordinate(
  value: unknown,
  field: string,
  min: number,
  max: number,
): number | null {
  if (value === null || value === undefined || value === '') return null;
  const num = typeof value === 'number' ? value : Number(value);
  if (!Number.isFinite(num) || num < min || num > max) {
    throw new HttpsError('invalid-argument', `${field} is invalid.`);
  }
  return num;
}

function isValidPropertyImageUrl(url: string, propertyId: string): boolean {
  if (!url.startsWith('https://') || url.length > 700) return false;
  return (
    url.includes(`/properties%2F${propertyId}%2Fimages%2F`) ||
    url.includes(`/properties/${propertyId}/images/`)
  );
}

function parseProperty(value: unknown, propertyId: string): ParsedProperty {
  const input = asRecord(value);
  const title = requireString(input.title, 'title', 5, 120);
  const description = requireString(input.description, 'description', 20, 4000);
  const category = requireOneOf(input.category, 'category', CATEGORIES);
  const city = requireString(input.city, 'city', 2, 80);
  const state = requireString(input.state, 'state', 2, 80);
  const locality = requireString(input.locality, 'locality', 2, 100);
  const addressLine = optionalString(input.addressLine, 'addressLine', 200);
  const landmark = optionalString(input.landmark, 'landmark', 120);
  const pinCode = optionalString(input.pinCode, 'pinCode', 6);
  if (pinCode !== null && !/^[1-9][0-9]{5}$/.test(pinCode)) {
    throw new HttpsError('invalid-argument', 'pinCode is invalid.');
  }
  const monthlyRent = requireInt(input.monthlyRent, 'monthlyRent', 100, 10_000_000);
  const deposit = requireInt(input.deposit ?? 0, 'deposit', 0, 100_000_000);
  const furnishing = requireOneOf(input.furnishing, 'furnishing', FURNISHING);
  const latitude = optionalCoordinate(input.latitude, 'latitude', -90, 90);
  const longitude = optionalCoordinate(input.longitude, 'longitude', -180, 180);
  if ((latitude === null) !== (longitude === null)) {
    throw new HttpsError(
      'invalid-argument',
      'Both latitude and longitude are required together.',
    );
  }

  const rawImages = Array.isArray(input.imageUrls) ? input.imageUrls : [];
  if (rawImages.length > MAX_IMAGES) {
    throw new HttpsError('invalid-argument', 'Too many images.');
  }
  const imageUrls = rawImages.map((item) => {
    const url = trimmedString(item);
    if (!isValidPropertyImageUrl(url, propertyId)) {
      throw new HttpsError('invalid-argument', 'imageUrls is invalid.');
    }
    return url;
  });
  if (new Set(imageUrls).size !== imageUrls.length) {
    throw new HttpsError('invalid-argument', 'Duplicate images are not allowed.');
  }

  let availableFrom: Timestamp | null = null;
  if (typeof input.availableFrom === 'string' && input.availableFrom.trim()) {
    const parsed = Date.parse(input.availableFrom);
    if (Number.isNaN(parsed)) {
      throw new HttpsError('invalid-argument', 'availableFrom is invalid.');
    }
    availableFrom = Timestamp.fromMillis(parsed);
  }

  return {
    title,
    description,
    category,
    city,
    state,
    locality,
    addressLine,
    landmark,
    pinCode,
    latitude,
    longitude,
    monthlyRent,
    deposit,
    furnishing,
    imageUrls,
    availableFrom,
  };
}

/**
 * Creates or updates an owner's listing.
 *
 * - Create: omit `propertyId`. Images must be uploaded after the draft exists
 *   (the draft id is returned), then sent in a follow-up update.
 * - Update: ownership is checked from the stored document. Listings that are
 *   under review cannot be edited; any other owner edit resets moderation
 *   fields and moves the listing to `draft` or `pendingApproval`.
 * - Server-managed fields (`status`, `isFeatured`, `ownerVerified`,
 *   `publishedAt`, moderation metadata) can never be set by the caller.
 */
export const saveProperty = onCall({ region: REGION }, async (request) => {
  const uid = await requireOwner(request);
  await enforceRateLimit(uid, 'property_write', PROPERTY_WRITE_LIMIT);

  const data = asRecord(request.data);
  const rawPropertyId = trimmedString(data.propertyId);
  const submitForReview = data.submitForReview === true;
  const db = getFirestore();

  if (!rawPropertyId) {
    const parsed = parseProperty(data.property, '');
    if (parsed.imageUrls.length > 0) {
      throw new HttpsError(
        'invalid-argument',
        'Create the draft before uploading listing images.',
      );
    }
    const ref = db.collection('properties').doc();
    const status = submitForReview ? 'pendingApproval' : 'draft';
    await ref.create({
      ...parsed,
      ownerId: uid,
      status,
      isFeatured: false,
      ownerVerified: false,
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
      publishedAt: null,
      moderatedBy: null,
      moderatedAt: null,
      rejectionReason: null,
    });
    return { propertyId: ref.id, status };
  }

  const propertyId = requireId(rawPropertyId, 'propertyId');
  const parsed = parseProperty(data.property, propertyId);
  const ref = db.collection('properties').doc(propertyId);

  const status = await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    if (!snapshot.exists) {
      throw new HttpsError('not-found', 'Property not found.');
    }
    const current = snapshot.data() ?? {};
    if (current.ownerId !== uid) {
      throw new HttpsError(
        'permission-denied',
        'You can only edit your own properties.',
      );
    }
    if (current.status === 'pendingApproval') {
      throw new HttpsError(
        'failed-precondition',
        'This listing is under review and cannot be edited right now.',
      );
    }
    const nextStatus = submitForReview ? 'pendingApproval' : 'draft';
    transaction.update(ref, {
      ...parsed,
      status: nextStatus,
      updatedAt: FieldValue.serverTimestamp(),
      publishedAt: null,
      moderatedBy: null,
      moderatedAt: null,
      rejectionReason: null,
    });
    return nextStatus;
  });

  return { propertyId, status };
});

/** Deletes an owner's own listing and its uploaded media. */
export const deleteProperty = onCall({ region: REGION }, async (request) => {
  const uid = await requireOwner(request);
  await enforceRateLimit(uid, 'property_write', PROPERTY_WRITE_LIMIT);

  const data = asRecord(request.data);
  const propertyId = requireId(data.propertyId, 'propertyId');
  const ref = getFirestore().collection('properties').doc(propertyId);
  const snapshot = await ref.get();
  if (!snapshot.exists) {
    throw new HttpsError('not-found', 'Property not found.');
  }
  if (snapshot.data()?.ownerId !== uid) {
    throw new HttpsError(
      'permission-denied',
      'You can only delete your own properties.',
    );
  }

  await deleteStoragePrefix(`properties/${propertyId}/`);
  await ref.delete();
  return { propertyId, deleted: true };
});

/** Approves or rejects a listing that is awaiting moderation. */
export const moderateProperty = onCall({ region: REGION }, async (request) => {
  const adminUid = requireAdmin(request);
  await enforceRateLimit(adminUid, 'admin_action', ADMIN_ACTION_LIMIT);

  const data = asRecord(request.data);
  const propertyId = requireId(data.propertyId, 'propertyId');
  const decision = trimmedString(data.decision);
  if (decision !== 'approve' && decision !== 'reject') {
    throw new HttpsError('invalid-argument', 'decision must be approve or reject.');
  }
  const reason = optionalString(data.reason, 'reason', 500);
  if (reason !== null && reason.length < 3) {
    throw new HttpsError('invalid-argument', 'reason is too short.');
  }

  const db = getFirestore();
  const ref = db.collection('properties').doc(propertyId);

  const result = await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(ref);
    if (!snapshot.exists) {
      throw new HttpsError('not-found', 'Property not found.');
    }
    const property = snapshot.data() ?? {};
    if (property.status !== 'pendingApproval') {
      throw new HttpsError(
        'failed-precondition',
        'Only listings pending approval can be moderated.',
      );
    }
    const ownerId = typeof property.ownerId === 'string' ? property.ownerId : '';
    const title = typeof property.title === 'string' ? property.title : 'Listing';

    if (decision === 'approve') {
      const verification = await transaction.get(
        db.collection('owner_verifications').doc(ownerId),
      );
      const ownerVerified =
        verification.exists && verification.data()?.status === 'approved';
      transaction.update(ref, {
        status: 'approved',
        publishedAt: FieldValue.serverTimestamp(),
        updatedAt: FieldValue.serverTimestamp(),
        moderatedBy: adminUid,
        moderatedAt: FieldValue.serverTimestamp(),
        rejectionReason: null,
        ownerVerified,
      });
      return { ownerId, title, status: 'approved' as const };
    }

    transaction.update(ref, {
      status: 'rejected',
      updatedAt: FieldValue.serverTimestamp(),
      moderatedBy: adminUid,
      moderatedAt: FieldValue.serverTimestamp(),
      rejectionReason: reason,
    });
    return { ownerId, title, status: 'rejected' as const };
  });

  const approved = result.status === 'approved';
  await writeAudit({
    actorUid: adminUid,
    action: approved ? 'property.approve' : 'property.reject',
    targetType: 'property',
    targetId: propertyId,
    summary: approved
      ? `Approved listing "${result.title}" (${propertyId}).`
      : `Rejected listing "${result.title}" (${propertyId}).`,
  });

  if (result.ownerId) {
    await notifyUser(result.ownerId, {
      title: approved ? 'Listing approved' : 'Listing needs changes',
      body: approved
        ? `"${result.title}" is now live on MGARH.`
        : reason
          ? `"${result.title}" was not approved. Reason: ${reason}`
          : `"${result.title}" was not approved. Edit and resubmit it for review.`,
      type: 'property',
      data: { propertyId, route: '/owner/properties' },
    });
  }

  return { propertyId, status: result.status };
});
