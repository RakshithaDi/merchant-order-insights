# Merchant Order Insights

Flutter merchant app for following customer order shipping progress. The UI follows the [Assignment for App Candidate](https://www.figma.com/design/geBwdFeOod9Z4zbS22Aqcf/Assignment-for-App-Candidate?node-id=0-1) design.

## What the app does

- Loading page with the merchant logo
- Email and password login, Remember Me, and forgot password
- Dashboard widgets for order, finance, and status statistics
- Orders grouped by status
- Excel download of the visible orders
- Order details, history, invoice history, and remarks, including adding a remark
- Order location tracking
- Notification when an order status changes

## Setup

1. Install Flutter 3.38 or newer.
2. From this folder, install packages:

```bash
flutter pub get
```

3. Start the local mock server:

```bash
dart run tool/mock_server.dart
```

4. In another terminal, run the app:

```bash
flutter run
```

Demo login:

- Email: `merchant@curfox.lk`
- Password: `Password123`

The app calls `http://127.0.0.1:8088` on iOS Simulator and `http://10.0.2.2:8088` on the Android emulator. Override the base URL when needed:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8088
```

## Postman mock server

The same routes can be hosted on a Postman mock server.

1. Import [`postman/merchant_order_insights.postman_collection.json`](postman/merchant_order_insights.postman_collection.json).
2. Create a mock server from that collection, or point the collection at the local server with `baseUrl` set to `http://127.0.0.1:8088`.
3. To update an order status from Postman, send:

```http
POST http://127.0.0.1:8088/orders/ord-002/status
Content-Type: application/json

{ "status": "delivered" }
```

The signed-in app polls orders and shows a notification when a status changes.

## Firebase and Google Maps

The app is connected to the Firebase project `merchant-order-insights`.

- Android package: `lk.curfox.merchant_order_insights`
- iOS bundle id: `lk.curfox.merchantOrderInsights`
- Config files: `android/app/google-services.json`, `ios/Runner/GoogleService-Info.plist`, and `lib/firebase_options.dart`

Excel downloads write a record to the `order_exports` collection when Firebase initializes. Status changes still show a local notification, and Firebase Cloud Messaging is registered when the project is available.

Google Maps uses the demo key by default. Tracking shows pickup, rider position, destination, and the route on the map. Override the key when needed:

```bash
flutter run --dart-define=MAPS_API_KEY=your_key
```

## Screenshots

| Splash | Login | Dashboard |
| --- | --- | --- |
| ![Splash](docs/screenshots/01-splash.png) | ![Login](docs/screenshots/02-login.png) | ![Dashboard](docs/screenshots/03-dashboard.png) |

| Status statistics | Menu | Orders |
| --- | --- | --- |
| ![Status statistics](docs/screenshots/04-status-statistics.png) | ![Menu](docs/screenshots/05-menu.png) | ![Orders](docs/screenshots/06-orders.png) |

| Order list | Order details | Remarks |
| --- | --- | --- |
| ![Order list](docs/screenshots/07-order-list.png) | ![Order details](docs/screenshots/08-order-details.png) | ![Remarks](docs/screenshots/09-remarks.png) |

| Tracking | Notifications |
| --- | --- |
| ![Tracking](docs/screenshots/10-tracking.png) | ![Notifications](docs/screenshots/11-notifications.png) |

## Implementation approach

The project uses BLoC and separates UI from business logic.

- `lib/core` holds theme, routing helpers, API client, and session storage.
- `lib/features/auth`, `dashboard`, `orders`, `tracking`, and `notifications` each own their models, repositories, and screens.
- Repositories talk to the mock API through Dio.
- Session tokens are stored with `flutter_secure_storage` when Remember Me is selected.

## Tests

```bash
flutter test
```

## Covered requirements

- Loading page with merchant logo
- Login with email and password
- Order, finance, and status statistic widgets
- Orders displayed by status
- Excel download, with Firestore storage when Firebase is configured
- View remarks and add remarks
- Order location tracking
- Push-style notification when an order status changes
- Mock API and Postman collection
- BLoC structure, error messages, and unit tests

## Notes and challenges

- A hosted Postman mock cannot keep mutable remarks and status changes as easily as the local server, so the local mock is the default backend and the collection documents the same contract.
- Firebase is connected to project `merchant-order-insights`, and Google Maps uses the configured demo key.
- Status-change notifications are delivered locally, and through Firebase Messaging when the device can receive them.
- The Figma file does not define a tracking screen, so that screen follows the same colors, cards, and navigation pattern.
