# Smart Commute

A ride-sharing app for daily inter-city travellers, built with Flutter and Firebase. Drivers publish trips, passengers search by route and request seats, and both sides can chat.

> Final Year Project, BS Computer Science. Under active development.

## Features

- **Accounts:** email and password sign-up and login, with an optional cropped profile photo (stored as a local file path, so it shows only on the device that picked it).
- **One account, both roles:** any user can drive on one trip and ride on another.
- **Vehicles:** register vehicles and choose one when publishing a ride.
- **Publish rides:** route, stopovers, date and time, seats, fare per passenger and a driver note.
- **Search rides:** upcoming rides matching origin and destination, soonest first. The last three searches are saved on the device.
- **Seat requests:** passengers request seats; drivers accept or decline. Acceptance runs in a Firestore transaction.
- **Trip status:** drivers start and finish rides, and confirmed passengers are notified in-app.
- **Chat:** real-time messaging, one conversation per pair of users.
- **In-app notifications:** notification list with an unread badge.

## Tech stack

| Layer | Technology |
| --- | --- |
| App | Flutter, Dart |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| Local storage | shared_preferences |
| State | `setState` and `StreamBuilder` |

## Project structure

```
lib/
├── models/     Data classes and Firestore mapping
├── services/   Auth, rides, bookings, chat, notifications, vehicles
├── screens/    App screens
├── widgets/    Reusable UI components
├── theme/      Colours, typography, component themes
└── utils/      Validators, formatters, debouncer
```

Some screens and widgets also query Firestore directly.

## Data model

| Collection | Holds | Key fields |
| --- | --- | --- |
| `users` | Profiles | `firstName`, `lastName`, `phoneNumber`, `profession`, `gender`, `fcmToken` |
| `vehicles` | Registered vehicles | `userId`, `vehicleType`, `model`, `licensePlate`, `totalSeats` |
| `rides` | Published trips | `driverId`, `vehicleId`, `leavingFrom`, `goingTo`, `departureTime`, `seatsRemaining`, `rideStatus` |
| `bookings` | Seat requests | `rideId`, `passengerId`, `driverId`, `seatsBooked`, `totalPrice`, `status` |
| `chats/{uidA_uidB}` | Conversation summary | `participantIds`, `lastMessage`, `lastMessageTime` |
| `chats/{id}/messages` | Messages | `senderId`, `text`, `timestamp` |
| `notifications` | In-app alerts | `receiverId`, `type`, `isRead`, `timestamp` |

## Booking flow

```mermaid
sequenceDiagram
    participant P as Passenger
    participant F as Firestore
    participant D as Driver
    P->>F: Create booking (pending)
    P->>F: Create notification for driver
    D->>F: Accept (transaction)
    Note over F: Check still pending and seats available,<br/>then confirm and reduce seats
    D->>F: Create notification for passenger
```

## Design decisions

- **Transactional seat acceptance:** the booking status and remaining seats are read and updated atomically, which prevents overbooking when requests are accepted at the same time.
- **Deterministic chat IDs:** the two user IDs are sorted and joined, so both users always reach the same conversation.
- **Denormalised driver name:** stored on each ride to avoid an extra user lookup per search result.

## Getting started

### Requirements

- Flutter 3.44 or later
- Android Studio or VS Code, with an Android device or emulator
- A Firebase project

### Setup

```bash
git clone https://github.com/wardah01/smart-commute.git
cd smart-commute
flutter pub get
dart pub global activate flutterfire_cli
flutterfire configure   # connects the app to your Firebase project
flutter run
```

In the Firebase console, enable **Email/Password** authentication, create a **Cloud Firestore** database, and set security rules (none are included in this repository).

Create these composite indexes:

| Collection | Fields |
| --- | --- |
| `rides` | `leavingFrom` ↑, `goingTo` ↑, `departureTime` ↑ |
| `notifications` | `receiverId` ↑, `timestamp` ↓ |
| `chats` | `participantIds` (array), `lastMessageTime` ↓ |

Android is the primary target. Other platform folders are present but have not been verified.

## Known limitations

- Search needs an exact origin and destination (case-insensitive). Stopovers are not searched.
- Push notifications are not yet delivered: the app saves an FCM token at login, but nothing sends messages to it.
- Automated tests are not yet written (`test/widget_test.dart` is the Flutter template).

## Roadmap

- [ ] Firestore security rules and index files in the repository
- [ ] Push notifications through Cloud Functions
- [ ] Profile photo upload to Firebase Storage
- [ ] Stopover-aware search
- [ ] State management with BLoC/Cubit
- [ ] Unit and widget tests
