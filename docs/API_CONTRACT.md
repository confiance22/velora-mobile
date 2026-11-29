# VELORA API Contract

Verified against the deployed backend (`https://velora-backend.fly.dev/v3/api-docs`) and the Java sources in `backend/`. All routes are served under `/api`. The Flutter app uses the base URL from `API_BASE_URL`, defaulting to `https://velora-backend.fly.dev/api`.

## Transport and authentication

- HTTPS only. No cleartext traffic is enabled in the Android app.
- Public routes: `POST /auth/register`, `POST /auth/login`, `GET /bikes`, `GET /bikes/{id}`, `GET /bikes/{id}/availability`.
- Protected routes require `Authorization: Bearer <JWT>`.
- The JWT is returned by both auth endpoints and stored in `flutter_secure_storage`.
- On HTTP 401 the app clears the token and routes to login.
- Native Android does not use browser CORS; no backend CORS change is needed for the app. The existing web CORS origin stays unchanged.

## Enums

| Enum | Values |
| --- | --- |
| `BikeType` | `CITY`, `MOUNTAIN`, `ELECTRIC` |
| `BikeStatus` | `AVAILABLE`, `MAINTENANCE` |
| `BookingStatus` | `PENDING`, `CONFIRMED`, `ACTIVE`, `COMPLETED`, `CANCELLED` |
| `Role` | `USER`, `ADMIN` |

## Error format

Every failure uses the same envelope:

```json
{
  "timestamp": "2026-11-29T12:00:00Z",
  "status": 400,
  "error": "Validation Failed",
  "message": "Request validation failed",
  "path": "/api/auth/register",
  "fieldErrors": {
    "email": "must be a well-formed email address"
  }
}
```

`fieldErrors` is always present but may be empty. Common statuses:

- `400` validation/bad request (includes field errors where applicable)
- `401` invalid credentials or missing/invalid JWT
- `403` forbidden action
- `404` resource not found
- `409` duplicate email, booking conflict, bike unavailable
- `500` unexpected server error

The app maps these to friendly messages and surfaces `fieldErrors` inline on forms.

## Auth

### `POST /auth/register`

Request:

```json
{
  "fullName": "Ada Rider",
  "email": "ada@example.com",
  "password": "at-least-8-chars",
  "phone": "+1 555 010 2030"
}
```

Validation: `fullName` required, max 120; `email` required/valid, max 160; `password` 8–72; `phone` 7–30 chars matching `^[+0-9()\-\s]{7,30}$`.

Response `201`: `AuthResponse`.

```json
{
  "token": "<jwt>",
  "user": {
    "id": 1,
    "fullName": "Ada Rider",
    "email": "ada@example.com",
    "phone": "+1 555 010 2030",
    "role": "USER",
    "createdAt": "2026-11-29T12:00:00"
  }
}
```

### `POST /auth/login`

Request: `{ "email": "...", "password": "..." }`. Response `200`: `AuthResponse` (same shape as above).

### `GET /auth/me`

Protected. Response `200`: `UserResponse` (the `user` object above).

## Bikes

### `GET /bikes`

Query params (all optional): `type`, `status`, `minPrice`, `maxPrice`, `color`, `page`, `size`, `sort`. Defaults: `size=12`, `sort=name`. Spring `Page<BikeResponse>` response:

```json
{
  "content": [
    {
      "id": 1,
      "name": "Velora City",
      "type": "CITY",
      "description": "...",
      "pricePerHour": 12.00,
      "pricePerDay": 79.00,
      "colorOptions": ["#C6FF00", "#00E5FF"],
      "modelUrl": "city.glb",
      "imageUrl": "https://...",
      "status": "AVAILABLE",
      "specs": { "Range": "60 km", "Weight": "14 kg" }
    }
  ],
  "pageable": { "pageNumber": 0, "pageSize": 12, "offset": 0, "paged": true, "unpaged": false, "sort": { "sorted": true, "unsorted": false, "empty": false } },
  "last": true,
  "totalElements": 6,
  "totalPages": 1,
  "first": true,
  "size": 12,
  "number": 0,
  "sort": [],
  "numberOfElements": 6,
  "empty": false
}
```

### `GET /bikes/{id}`

Response `200`: `BikeResponse`.

### `GET /bikes/{id}/availability?from=<ISO-8601>&to=<ISO-8601>`

`from` and `to` are required ISO date-times, for example `2026-12-01T09:00:00`.

```json
{
  "bikeId": 1,
  "from": "2026-12-01T09:00:00",
  "to": "2026-12-01T12:00:00",
  "available": false,
  "conflicts": [
    { "start": "2026-12-01T10:00:00", "end": "2026-12-01T11:00:00", "status": "CONFIRMED" }
  ]
}
```

## Bookings

### `POST /bookings`

Protected. Request:

```json
{
  "bikeId": 1,
  "startTime": "2026-12-01T09:00:00",
  "endTime": "2026-12-01T12:00:00"
}
```

Validation: `bikeId` positive; `startTime` future; `endTime` after `startTime`. The client must not send a price. The server recalculates it as the cheaper of hourly-for-exact-minutes and daily-for-started-days, rounded to two decimals. New bookings start as `PENDING`.

Response `201`: `BookingResponse`:

```json
{
  "id": 10,
  "bikeId": 1,
  "bike": { "...": "BikeResponse" },
  "user": { "...": "UserResponse" },
  "startTime": "2026-12-01T09:00:00",
  "endTime": "2026-12-01T12:00:00",
  "totalPrice": 36.00,
  "status": "PENDING",
  "createdAt": "2026-11-29T12:00:00"
}
```

Overlaps return `409` with message `This bike is already booked for part of the requested period`.

### `GET /bookings/my`

Protected. Response `200`: array of `BookingResponse`, newest start time first.

### `PATCH /bookings/{id}/cancel`

Protected. Response `200`: `BookingResponse` with status `CANCELLED`. Only the owner (or an admin) may cancel; only `PENDING`/`CONFIRMED` bookings, and only before `startTime`. Violations return `400` or `403`.

## Admin endpoints (not used by the mobile app)

- `GET /admin/stats` → `{ "totalBikes": 6, "activeRentals": 0, "totalBookings": 0, "revenue": 0 }`
- `GET /bookings?page&size&sort` → `Page<BookingResponse>`
- `PATCH /bookings/{id}/status` with `{ "status": "CONFIRMED" }`
- `POST /bikes`, `PUT /bikes/{id}`, `DELETE /bikes/{id}` with `BikeRequest`

## Backend changes required

None for the implemented app. The mobile app does not require CORS changes and does not send prices.

Not implemented because the backend does not support it: editing `fullName`/`phone` from the app. There is no `PATCH /auth/me` or equivalent endpoint. Profile fields are read-only in the app. If editing is wanted later, add a protected profile-update endpoint to the backend rather than hacking around it in the client.
