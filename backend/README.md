### Backend

```bash
cd backend
npm install

# Create your environment file
cp .env.example .env
# Then open .env and set MONGO_URI and JWT_SECRET
```

Generate a secure JWT secret:

```bash
node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"
```

Seed sample flights and start the server:

```bash
npm run seed
npm run dev
```

The API runs at `http://localhost:5000`.

### Mobile App

```bash
cd frontend/flight_booking_app
flutter pub get
```

**Emulator:**
```bash
flutter run
```

**Physical device** — forward the port over USB:
```bash
adb reverse tcp:5000 tcp:5000
flutter run
```

Or pass your machine's LAN address directly:
```bash
flutter run --dart-define=API_URL=http://192.168.1.15:5000/api
```

---

## API Reference

### Authentication
| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/api/auth/register` | Create account |
| `POST` | `/api/auth/login` | Sign in |
| `POST` | `/api/auth/forgot-password` | Request reset code |
| `POST` | `/api/auth/reset-password` | Reset with OTP |
| `GET` | `/api/auth/profile` | Current user |
| `PUT` | `/api/auth/profile` | Update profile |
| `PUT` | `/api/auth/change-password` | Change password |

### Flights
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/flights/search` | Search with filters |
| `GET` | `/api/flights/airports` | All airports |
| `GET` | `/api/flights/popular` | Popular destinations |
| `GET` | `/api/flights/recommended` | Best deals |
| `GET` | `/api/flights/filter-meta` | Available filter ranges |
| `GET` | `/api/flights/:id` | Flight details |

### Bookings
| Method | Endpoint | Description |
|---|---|---|
| `POST` | `/api/bookings/quote` | Price quote |
| `POST` | `/api/bookings` | Create booking |
| `GET` | `/api/bookings` | User bookings |
| `GET` | `/api/bookings/stats` | Travel statistics |
| `PUT` | `/api/bookings/:id/cancel` | Cancel booking |

### Notifications
| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/api/notifications` | List notifications |
| `PUT` | `/api/notifications/:id/read` | Mark as read |
| `PUT` | `/api/notifications/read-all` | Mark all as read |
| `DELETE` | `/api/notifications/:id` | Delete one |

All booking and notification endpoints require an `Authorization: Bearer <token>` header.

---

## Roadmap

- [ ] Seat selection
- [ ] Payment gateway integration
- [ ] Push notifications
- [ ] Round-trip search results
- [ ] Unit and widget tests
- [ ] Multi-language support

---

## License

Released under the MIT License. See [LICENSE](LICENSE) for details.

---

<div align="center">

Built by **Naimat Ullah**

[LinkedIn](https://www.linkedin.com/in/niamat-ullah-23003331a/) · [GitHub](https://github.com/naimatullah32)

</div>