# Smart Commute

A cross-platform mobile ride-sharing application built with Flutter and Firebase, tailored specifically for daily inter-city travelers.

## 🛠️ Tech Stack & Architecture
- **Frontend:** Flutter & Dart
- **Backend:** Firebase (Auth, Firestore)
- **State Management:** Currently refactoring to **BLoC** to enforce a strict, scalable architectural pattern.

## 🚀 Solved Production-Level Challenges

### 1. Unified User Architecture (No Separate Driver/Passenger Split)
- **Challenge:** Designing an app where a single account can both offer and book rides without splitting the database into separate, redundant tables that cause sync lag.
- **Solution:** Engineered a single polymorphic user schema in Firestore. Roles are evaluated dynamically per trip context, reducing database query complexity and data redundancy.

### 2. Real-Time Stream & Cost Optimization
- **Challenge:** Constantly listening to active ride streams can cause massive battery drain and push Firebase read costs through the roof.
- **Solution:** Implemented local caching layer and strict query filtering based on active timeframes and localized geographical bounds to minimize network overhead.

## 🚧 Current Development Roadmap
-  **State Management Migration:** Transitioning UI business logic to **BLoC/Cubit** for strict unidirectional data flow and testability.
-  **Real-Time Push Notifications:** Integrating Firebase Cloud Messaging (FCM) to handle background trip alerts and user notifications.