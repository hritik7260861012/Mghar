/*
 * MGARH Firebase Cloud Messaging service worker (web).
 *
 * Replace every REPLACE_WITH_* value with the Web app configuration from
 * Firebase Console → Project settings → Your apps, then rebuild the web app.
 * These are public client identifiers, not secrets.
 *
 * Without real values this file is harmless: the Flutter app never registers
 * it while `lib/firebase_options.dart` is still a placeholder, and web push is
 * silently unavailable until Firebase is configured.
 */
importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.12.2/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'REPLACE_WITH_WEB_API_KEY',
  authDomain: 'REPLACE_WITH_PROJECT_ID.firebaseapp.com',
  projectId: 'REPLACE_WITH_PROJECT_ID',
  storageBucket: 'REPLACE_WITH_PROJECT_ID.appspot.com',
  messagingSenderId: 'REPLACE_WITH_SENDER_ID',
  appId: 'REPLACE_WITH_WEB_APP_ID',
});

const messaging = firebase.messaging();

// Background messages are rendered by the browser. Keep payloads free of
// private booking notes, identity data and contact details.
messaging.onBackgroundMessage((payload) => {
  const notification = payload.notification || {};
  self.registration.showNotification(notification.title || 'MGARH', {
    body: notification.body || '',
    icon: '/icons/Icon-192.png',
    badge: '/icons/Icon-192.png',
    data: payload.data || {},
  });
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const target = (event.notification.data && event.notification.data.link) || '/';
  event.waitUntil(clients.openWindow(target));
});
