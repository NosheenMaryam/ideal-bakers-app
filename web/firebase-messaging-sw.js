// Service worker for push notifications in Chrome (background messages).
// Firebase shows the notification by itself, so nothing else is needed here.
// Keep the config below the same as lib/firebase_options.dart (web part).
importScripts('https://www.gstatic.com/firebasejs/10.14.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.14.1/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: 'AIzaSyDFy96ZqhRs3IpaxaKZj5sHkamA4T0BILg',
  authDomain: 'idealapp-bf8ab.firebaseapp.com',
  projectId: 'idealapp-bf8ab',
  storageBucket: 'idealapp-bf8ab.firebasestorage.app',
  messagingSenderId: '6852123728',
  appId: '1:6852123728:web:1d875720d0daf592278555',
});

firebase.messaging();
