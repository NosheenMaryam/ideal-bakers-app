# Firestore structure (Ideal Bakers)

Firestore has **collections** (like tables) that contain **documents** (like rows).
You do NOT create these by hand. The app creates them automatically the first
time it saves data. The only things you create by hand are `admins/{uid}`
(and, if you want, the menu upload: see below).

## Collections

### `users/{uid}`  (uid = Firebase Authentication user id)
| field | type | meaning |
|---|---|---|
| name, email | string | from sign up |
| phone, address | string | saved at checkout / Profile |
| fcmTokens | array of strings | phone push tokens of this user's devices (written by the app) |
| createdAt | string | ISO time |

### `users/{uid}/cart/{itemId}`  (the cart of that user)
name, category, unit, imageUrl (string), price (number), quantity (number), addedAt (number)

### `orders/{orderId}`
| field | type | meaning |
|---|---|---|
| userId, customerName, customerEmail | string | who ordered |
| items | array of maps | each: itemId, name, category, unit, imageUrl, price, quantity (copy of the menu at that time) |
| subtotal, deliveryCharge, total | number | total = subtotal + deliveryCharge (Rs. 150 for Delivery, 0 for Pickup) |
| orderType | string | `Delivery` or `Pickup` |
| address, phone | string | |
| paymentMethod | string | `Cash` (Cash on Delivery / Pay at Pickup) |
| paymentStatus | string | `Unpaid` -> staff sets `Paid` when cash is received |
| status | string | see below |
| createdAt | timestamp | server time |

Order status flow (staff changes it):
`Placed` -> `Preparing` -> `Out for Delivery` (Delivery) or `Ready for Pickup` (Pickup) -> `Delivered`.
`Cancelled` can be set by the customer only while the status is `Placed`, or by staff any time.

### `cake_requests/{requestId}`
userId, name, phone, flavor, size, shape, message, details, imageBase64 (small picture as text),
neededDate, createdAt, **status**, **quotedPrice** (number), **adminNote** (string)

Cake request status flow:
`Pending` -> staff sets quotedPrice (+ adminNote) and status `Quoted` -> customer taps Accept (`Accepted`) or Decline (`Declined`)
-> staff continues with `Preparing` -> `Ready` -> `Completed` (or `Rejected`). A customer can cancel while `Pending`.

### `categories/{id}`  and  `items/{id}`  (the menu)
categories: name (string), imageUrl (string, optional), order (number)
items: name, category (must equal a category name), price (number), unit (`piece`, `Kg`, `Pound`...),
description, imageUrl (string, optional), available (boolean), popular (boolean)

The app shows the menu from Firestore. If these collections are empty it shows the
local menu from `lib/data/menu_data.dart`.

### `notifications/{id}`  (messages shown in the app's bell / Notifications screen)
userId (string, the customer), type (`order` or `cake`), refId (order id or cake request id), title, body (string),
read (boolean), createdAt (timestamp), pushSent (boolean, set by the website server after the phone push is sent).
The app writes "Order received" when an order is placed. The admin website writes one every time the bakery
changes an order status or sends / updates a cake price. The customer app shows a pop-up while it is open.

### `admins/{uid}`
Staff list. A document here makes that user an admin (see rules).

## One-time setup in the Firebase console
1. Authentication -> Sign-in method -> Email/Password: Enabled.
2. Firestore Database -> Create database (Production mode).
3. Firestore -> Rules -> paste the whole `firestore.rules` -> Publish.
4. Run the app, sign up (verify the email) and log in once.
5. Authentication -> Users -> copy YOUR User UID.
6. Firestore -> Start collection `admins` -> Document ID = your UID -> add a field `role` = `admin` -> Save.
7. In the app: Profile -> "Admin: upload menu to database" (shown only to admins). This copies the 31 items
   and 13 categories into `items` and `categories`.

## Testing the order flow without the website
Place an order in the app. In the console open `orders` -> your order -> change the field `status`
(`Preparing`, `Out for Delivery`...). The app updates by itself. For cake requests set `quotedPrice` and `status` = `Quoted`.
(Console edits are allowed because the console bypasses the rules.)
