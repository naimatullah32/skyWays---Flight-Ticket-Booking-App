<div align="center">

# ✈️ SkyWays

**A complete flight booking experience — from search to boarding pass.**

[![Flutter](https://img.shields.io/badge/Flutter-3.5-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.5-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Node.js](https://img.shields.io/badge/Node.js-20-339933?logo=node.js&logoColor=white)](https://nodejs.org)
[![MongoDB](https://img.shields.io/badge/MongoDB-8-47A248?logo=mongodb&logoColor=white)](https://mongodb.com)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

</div>

---

## Overview

SkyWays is a full-stack flight booking application. Travellers can search flights
across airports, narrow results by price, airline, stops and departure time, book
for multiple passengers, and manage their trips — all backed by a custom REST API.

The app is built on Clean Architecture with BLoC state management, and contains
**zero `setState()` calls** across the entire codebase.

---

## Screenshots

| Onboarding | Home | Search |
|:---:|:---:|:---:|
| <img src="screenshots/onboarding.png" width="220"/> | <img src="screenshots/home.png" width="220"/> | <img src="screenshots/search.png" width="220"/> |

| Flight Details | Booking | Dark Mode |
|:---:|:---:|:---:|
| <img src="screenshots/details.png" width="220"/> | <img src="screenshots/ticket.png" width="220"/> | <img src="screenshots/dark.png" width="220"/> |

---

## Features

**Authentication**
- Register, login and JWT session persistence
- Forgot password with OTP verification
- Secure token storage with automatic session restore

**Flight Search**
- Airport picker with live search across city, code and country
- Filter by price range, airline, stops, duration and departure slot
- Sort by price, duration or departure time
- Infinite scroll pagination

**Booking**
- Server-validated price quotes with full breakdown
- Multi-passenger forms with saved traveller details
- QR e-ticket generation
- Cancellation with 24-hour policy enforcement

**Trip Management**
- Upcoming, completed and cancelled tabs
- Booking statistics (trips taken, countries visited)
- In-app notifications with swipe-to-delete

**Experience**
- Full dark mode, persisted across sessions
- Shimmer loading, empty and error states
- Pull-to-refresh and offline fallback

---

## Tech Stack

### Mobile
| Purpose | Package |
|---|---|
| State management | `flutter_bloc`, `equatable` |
| Networking | `dio`, `pretty_dio_logger`, `connectivity_plus` |
| Dependency injection | `get_it` |
| Storage | `flutter_secure_storage`, `shared_preferences` |
| UI | `google_fonts`, `shimmer`, `smooth_page_indicator`, `qr_flutter` |

### Backend
| Purpose | Package |
|---|---|
| Server | `express` |
| Database | `mongoose` |
| Auth | `jsonwebtoken`, `bcryptjs` |
| Validation | `express-validator` |
| Security | `cors`, `express-rate-limit` |

---

## Architecture

```
┌─────────────┐
│     UI      │  Widgets — no business logic
└──────┬──────┘
       │ events / states
┌──────▼──────┐
│    BLoC     │  Business rules, state transitions
└──────┬──────┘
       │
┌──────▼──────┐
│ Repository  │  Abstract interface + implementation
└──────┬──────┘
       │
┌──────▼──────┐
│   Service   │  Dio client, interceptors, exception mapping
└──────┬──────┘
       │ HTTP
┌──────▼──────┐
│   Backend   │  Express → Controller → Model → MongoDB
└─────────────┘
```

**Key decisions**

- Every screen owns a BLoC; the UI communicates only through events and states
- Repositories are abstract, so any data source can be swapped without touching BLoCs
- `DioException` is mapped to domain exceptions before it reaches the presentation layer
- The dashboard fetches four endpoints in parallel, cutting load time significantly
- Pricing is calculated server-side to prevent client-side tampering
- Notification actions update optimistically with automatic rollback on failure

---

## Project Structure

```
flight-booking-app/
├── backend/
│   └── src/
│       ├── config/          # Database connection
│       ├── models/          # Mongoose schemas
│       ├── controllers/     # Request handlers
│       ├── routes/          # API endpoints
│       ├── middleware/      # Auth, validation, error handling
│       ├── utils/           # Helpers, response formatters
│       └── seeder/          # Sample flight data
│
└── frontend/flight_booking_app/
    └── lib/
        ├── Bloc/            # State management per feature
        ├── Config/          # Colors, themes, routes, components
        ├── Data/            # Network layer, exceptions, responses
        ├── Models/          # Data models
        ├── Repository/      # Data access contracts
        ├── Services/        # Storage, splash, API
        ├── Utils/           # Extensions, validators, enums
        └── View/            # Screens
```

---

## Getting Started

### Prerequisites

- Flutter SDK 3.5 or higher
- Node.js 18 or higher
- MongoDB (local or Atlas)

