# Phone push notifications (FCM): setup

How it works
1. The customer's app saves the phone's token in Firestore (`users/{uid}.fcmTokens`).
2. When staff change an order / cake status on the website, the website saves a message in
   `notifications` (the bell in the app) and asks the website server (`server.js`) to send a push.
3. The server checks that the caller is staff, reads the message, and sends it with Firebase Cloud Messaging.
4. The phone shows the notification, even when the app is closed. Tapping it opens the order.

The in-app bell and pop-up work WITHOUT any of this. This setup only adds the phone push.

## A. Website server (one time)
1. Firebase Console -> Project settings (gear) -> **Service accounts** -> **Generate new private key** -> Download.
2. Rename the file to `serviceAccountKey.json` and put it in the website folder (next to `server.js`).
   Never share this file, never upload it to GitHub or Netlify. (`.gitignore` already skips it.)
3. In the website folder terminal:
       npm install
       npm install firebase-admin
4. Start the server:
       $env:PORT=5001; node server.js
5. Open `http://localhost:5001/login.html` and login as staff.

## B. Android phone (the real push)
1. Connect the phone with USB (Developer options -> USB debugging ON). `flutter devices` must show it.
2. In the app folder:
       flutter pub get
       flutter run -d <your-device-id>
3. Login in the app. Android 13+ asks "Allow notifications?" -> **Allow**.
4. Check Firestore -> `users` -> your user: a field `fcmTokens` (array) must exist.

## C. Chrome push (optional)
1. Firebase Console -> Project settings -> **Cloud Messaging** -> Web configuration -> **Generate key pair**.
2. Copy the key and paste it in the app's `lib/config.dart` -> `vapidKey`.
3. Run the app in Chrome, login, click **Allow** when Chrome asks about notifications.

## D. Test
1. In the app, place an order. Then put the app in the background or close it.
2. On the website, open the order and press **Start preparing**.
3. The phone shows "Your order is being prepared". Tap it: the order opens.
4. Website server terminal prints:  `push: "Your order is being prepared" -> 1 sent, 0 failed`
5. Firestore `notifications` document now has `pushSent: true`.

## If nothing arrives
| Problem | Fix |
|---|---|
| Browser console says "Phone push not sent (503)" | `serviceAccountKey.json` missing, or `npm install firebase-admin` not done. Read the `hint` in the server terminal. Restart the server. |
| 401 / 403 | Login again on the website. The account must be in `admins`. |
| "customer has no registered phone" | The customer never allowed notifications, or has not logged in on that phone. Check `users/{uid}.fcmTokens`. |
| Works on Chrome but not on the phone | Phone must have internet and notifications allowed (Settings -> Apps -> Ideal Bakers -> Notifications). |
| Website opened on Netlify | Phone push is OFF there (Netlify serves only static files). In-app messages still work. For push in production use a Node host (Render, Railway) or Firebase Cloud Functions. |

## Good to know
- The laptop running `server.js` must be ON for push to be sent.
- Push works on Android and Chrome. iOS is not set up.
