import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { after, before, beforeEach, describe, it } from 'node:test';
import { fileURLToPath } from 'node:url';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
} from 'firebase/firestore';
import {
  deleteObject,
  getBytes,
  ref,
  uploadBytes,
} from 'firebase/storage';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(__dirname, '..', '..');

let testEnv;

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: 'demo-mgarh-rules',
    firestore: {
      rules: readFileSync(path.join(root, 'firestore.rules'), 'utf8'),
    },
    storage: {
      rules: readFileSync(path.join(root, 'storage.rules'), 'utf8'),
    },
  });
});

after(async () => {
  await testEnv?.cleanup();
});

beforeEach(async () => {
  await testEnv.clearFirestore();
  await testEnv.clearStorage();
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, 'users/owner1'), {
      uid: 'owner1',
      role: 'owner',
      accountStatus: 'active',
    });
    await setDoc(doc(db, 'users/renter1'), {
      uid: 'renter1',
      role: 'renter',
      accountStatus: 'active',
    });
    await setDoc(doc(db, 'users/suspended1'), {
      uid: 'suspended1',
      role: 'owner',
      accountStatus: 'suspended',
    });
    await setDoc(doc(db, 'properties/prop1'), {
      ownerId: 'owner1',
      status: 'approved',
      title: 'Approved listing',
    });
    await setDoc(doc(db, 'properties/draft1'), {
      ownerId: 'owner1',
      status: 'draft',
      title: 'Draft listing',
    });
    await setDoc(doc(db, 'owner_verifications/owner1'), {
      status: 'pending',
      documentPaths: ['verification_documents/owner1/id.jpg'],
    });
    await setDoc(doc(db, 'admin_audit_logs/log1'), {
      action: 'property.approve',
    });
  });
});

describe('devices (push tokens)', () => {
  it('lets an active owner save a valid device token', async () => {
    const db = testEnv.authenticatedContext('owner1').firestore();
    await assertSucceeds(
      setDoc(doc(db, 'users/owner1/devices/token-1'), {
        platform: 'android',
        token: 'fcm-token-value-that-is-long-enough-123456',
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      }),
    );
  });

  it('rejects a device doc without the raw token field', async () => {
    const db = testEnv.authenticatedContext('owner1').firestore();
    await assertFails(
      setDoc(doc(db, 'users/owner1/devices/token-1'), {
        platform: 'android',
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      }),
    );
  });

  it('rejects invalid platform values and short tokens', async () => {
    const db = testEnv.authenticatedContext('owner1').firestore();
    await assertFails(
      setDoc(doc(db, 'users/owner1/devices/token-1'), {
        platform: 'linux',
        token: 'fcm-token-value-that-is-long-enough-123456',
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      }),
    );
    await assertFails(
      setDoc(doc(db, 'users/owner1/devices/token-2'), {
        platform: 'android',
        token: 'short',
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      }),
    );
  });

  it('rejects writes from suspended accounts and other users', async () => {
    const suspended = testEnv.authenticatedContext('suspended1').firestore();
    await assertFails(
      setDoc(doc(suspended, 'users/suspended1/devices/token-1'), {
        platform: 'android',
        token: 'fcm-token-value-that-is-long-enough-123456',
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      }),
    );
    const renter = testEnv.authenticatedContext('renter1').firestore();
    await assertFails(
      setDoc(doc(renter, 'users/owner1/devices/token-1'), {
        platform: 'android',
        token: 'fcm-token-value-that-is-long-enough-123456',
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      }),
    );
  });
});

describe('properties', () => {
  it('allows anonymous reads only for approved listings', async () => {
    const db = testEnv.unauthenticatedContext().firestore();
    await assertSucceeds(getDoc(doc(db, 'properties/prop1')));
    await assertFails(getDoc(doc(db, 'properties/draft1')));
  });

  it('lets the owner read their own draft but not other renters', async () => {
    const ownerDb = testEnv.authenticatedContext('owner1').firestore();
    await assertSucceeds(getDoc(doc(ownerDb, 'properties/draft1')));
    const renterDb = testEnv.authenticatedContext('renter1').firestore();
    await assertFails(getDoc(doc(renterDb, 'properties/draft1')));
  });

  it('denies every client write, even for the owner', async () => {
    const ownerDb = testEnv.authenticatedContext('owner1').firestore();
    await assertFails(
      setDoc(doc(ownerDb, 'properties/new1'), {
        ownerId: 'owner1',
        status: 'approved',
      }),
    );
    await assertFails(
      updateDoc(doc(ownerDb, 'properties/draft1'), { status: 'approved' }),
    );
    await assertFails(deleteDoc(doc(ownerDb, 'properties/draft1')));
  });
});

describe('owner_verifications', () => {
  it('is readable only by the owner and admins, never client-writable', async () => {
    const ownerDb = testEnv.authenticatedContext('owner1').firestore();
    await assertSucceeds(getDoc(doc(ownerDb, 'owner_verifications/owner1')));
    await assertFails(
      setDoc(doc(ownerDb, 'owner_verifications/owner1'), {
        status: 'approved',
      }),
    );
    const renterDb = testEnv.authenticatedContext('renter1').firestore();
    await assertFails(getDoc(doc(renterDb, 'owner_verifications/owner1')));
    const adminDb = testEnv
      .authenticatedContext('admin1', { admin: true })
      .firestore();
    await assertSucceeds(getDoc(doc(adminDb, 'owner_verifications/owner1')));
  });
});

describe('rate limits, audit logs and Phase 3 reservations', () => {
  it('denies all client access to rate_limits', async () => {
    const adminDb = testEnv
      .authenticatedContext('admin1', { admin: true })
      .firestore();
    await assertFails(getDoc(doc(adminDb, 'rate_limits/property_write_owner1')));
    await assertFails(
      setDoc(doc(adminDb, 'rate_limits/property_write_owner1'), {
        count: 0,
      }),
    );
  });

  it('keeps audit logs read-only for admins', async () => {
    const adminDb = testEnv
      .authenticatedContext('admin1', { admin: true })
      .firestore();
    await assertSucceeds(getDoc(doc(adminDb, 'admin_audit_logs/log1')));
    await assertFails(
      setDoc(doc(adminDb, 'admin_audit_logs/log2'), { action: 'fake' }),
    );
    const renterDb = testEnv.authenticatedContext('renter1').firestore();
    await assertFails(getDoc(doc(renterDb, 'admin_audit_logs/log1')));
  });

  it('denies every booking_requests operation', async () => {
    const renterDb = testEnv.authenticatedContext('renter1').firestore();
    await assertFails(
      setDoc(doc(renterDb, 'booking_requests/req1'), {
        renterId: 'renter1',
        propertyId: 'prop1',
      }),
    );
    const adminDb = testEnv
      .authenticatedContext('admin1', { admin: true })
      .firestore();
    await assertFails(getDoc(doc(adminDb, 'booking_requests/req1')));
  });
});

describe('listing images in Storage', () => {
  const image = new Uint8Array([1, 2, 3, 4]);

  it('lets the active property owner upload and delete listing images', async () => {
    const storage = testEnv.authenticatedContext('owner1').storage();
    const imageRef = ref(storage, 'properties/prop1/images/photo.jpg');
    await assertSucceeds(
      uploadBytes(imageRef, image, { contentType: 'image/jpeg' }),
    );
    await assertSucceeds(getBytes(imageRef));
    await assertSucceeds(deleteObject(imageRef));
  });

  it('rejects uploads from non-owners and suspended owners', async () => {
    const renterStorage = testEnv.authenticatedContext('renter1').storage();
    await assertFails(
      uploadBytes(
        ref(renterStorage, 'properties/prop1/images/photo.jpg'),
        image,
        { contentType: 'image/jpeg' },
      ),
    );
    const suspendedStorage = testEnv
      .authenticatedContext('suspended1')
      .storage();
    await assertFails(
      uploadBytes(
        ref(suspendedStorage, 'properties/prop1/images/photo.jpg'),
        image,
        { contentType: 'image/jpeg' },
      ),
    );
  });

  it('rejects non-image content types for listing images', async () => {
    const storage = testEnv.authenticatedContext('owner1').storage();
    await assertFails(
      uploadBytes(
        ref(storage, 'properties/prop1/images/photo.pdf'),
        image,
        { contentType: 'application/pdf' },
      ),
    );
  });

  it('keeps listing videos backend-only', async () => {
    const storage = testEnv.authenticatedContext('owner1').storage();
    await assertFails(
      uploadBytes(
        ref(storage, 'properties/prop1/videos/tour.mp4'),
        image,
        { contentType: 'video/mp4' },
      ),
    );
  });
});

describe('verification documents in Storage', () => {
  const document = new Uint8Array([9, 8, 7, 6]);

  it('is private to the owner and readable by admins', async () => {
    const ownerStorage = testEnv.authenticatedContext('owner1').storage();
    const docRef = ref(
      ownerStorage,
      'verification_documents/owner1/id.jpg',
    );
    await assertSucceeds(
      uploadBytes(docRef, document, { contentType: 'image/jpeg' }),
    );
    await assertSucceeds(getBytes(docRef));

    const renterStorage = testEnv.authenticatedContext('renter1').storage();
    await assertFails(
      getBytes(ref(renterStorage, 'verification_documents/owner1/id.jpg')),
    );

    const adminStorage = testEnv
      .authenticatedContext('admin1', { admin: true })
      .storage();
    await assertSucceeds(
      getBytes(ref(adminStorage, 'verification_documents/owner1/id.jpg')),
    );
  });

  it('rejects uploads into another user folder', async () => {
    const renterStorage = testEnv.authenticatedContext('renter1').storage();
    await assertFails(
      uploadBytes(
        ref(renterStorage, 'verification_documents/owner1/fake.jpg'),
        document,
        { contentType: 'image/jpeg' },
      ),
    );
  });
});
