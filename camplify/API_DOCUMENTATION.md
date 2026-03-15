# RV Marketplace API Documentation

Base URL: `http://localhost:3000`

## Authentication

All protected endpoints require a JWT token in the `Authorization` header:

```
Authorization: Bearer <token>
```

---

## Endpoints

### Authentication

#### POST /signup

Register a new user.

**Request Body:**
```json
{
  "name": "Jane Doe",
  "email": "jane@example.com",
  "password": "password123",
  "password_confirmation": "password123"
}
```

**Success Response:** `201 Created`
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "user": {
    "id": 1,
    "name": "Jane Doe",
    "email": "jane@example.com"
  }
}
```

**Error Response:** `422 Unprocessable Entity`
```json
{
  "errors": ["Email has already been taken"]
}
```

---

#### POST /login

Authenticate and receive a JWT.

**Request Body:**
```json
{
  "email": "jane@example.com",
  "password": "password123"
}
```

**Success Response:** `200 OK`
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "user": {
    "id": 1,
    "name": "Jane Doe",
    "email": "jane@example.com"
  }
}
```

**Error Response:** `401 Unauthorized`
```json
{
  "errors": ["Invalid email or password"]
}
```

---

### RV Listings

#### GET /listings

List all RV listings. **No authentication required.**

**Success Response:** `200 OK`
```json
[
  {
    "id": 1,
    "title": "Luxury Motorhome",
    "description": "A beautiful RV for your next adventure",
    "location": "Sydney",
    "price_per_day": "150.0",
    "user_id": 1,
    "created_at": "2026-03-13T06:00:00.000Z",
    "updated_at": "2026-03-13T06:00:00.000Z"
  }
]
```

---

#### GET /listings/:id

Show a single listing. **No authentication required.**

**Success Response:** `200 OK`
```json
{
  "id": 1,
  "title": "Luxury Motorhome",
  "description": "A beautiful RV for your next adventure",
  "location": "Sydney",
  "price_per_day": "150.0",
  "user_id": 1,
  "created_at": "2026-03-13T06:00:00.000Z",
  "updated_at": "2026-03-13T06:00:00.000Z"
}
```

**Error Response:** `404 Not Found`
```json
{
  "errors": ["Listing not found"]
}
```

---

#### POST /listings

Create a new listing. **Requires authentication.**

**Request Body:**
```json
{
  "title": "Luxury Motorhome",
  "description": "A beautiful RV for your next adventure",
  "location": "Sydney",
  "price_per_day": 150.00
}
```

**Success Response:** `201 Created`
```json
{
  "id": 1,
  "title": "Luxury Motorhome",
  "description": "A beautiful RV for your next adventure",
  "location": "Sydney",
  "price_per_day": "150.0",
  "user_id": 1,
  "created_at": "2026-03-13T06:00:00.000Z",
  "updated_at": "2026-03-13T06:00:00.000Z"
}
```

**Error Response:** `422 Unprocessable Entity`
```json
{
  "errors": ["Title can't be blank", "Price per day must be greater than 0"]
}
```

---

#### PATCH /listings/:id

Update a listing. **Requires authentication. Owner only.**

**Request Body:** (any subset of fields)
```json
{
  "title": "Updated Title",
  "price_per_day": 200.00
}
```

**Success Response:** `200 OK` — returns the updated listing.

**Error Responses:**
- `403 Forbidden` — not the listing owner
- `422 Unprocessable Entity` — validation errors

---

#### DELETE /listings/:id

Delete a listing. **Requires authentication. Owner only.**

**Success Response:** `204 No Content`

**Error Response:** `403 Forbidden` — not the listing owner

---

### Bookings

#### POST /listings/:listing_id/bookings

Create a booking request. **Requires authentication. Hirer only (not the listing owner).**

**Request Body:**
```json
{
  "start_date": "2026-04-01",
  "end_date": "2026-04-07"
}
```

**Success Response:** `201 Created`
```json
{
  "id": 1,
  "start_date": "2026-04-01",
  "end_date": "2026-04-07",
  "status": "pending",
  "user_id": 2,
  "rv_listing_id": 1,
  "listing": {
    "id": 1,
    "title": "Luxury Motorhome",
    "location": "Sydney",
    "price_per_day": "150.0"
  },
  "created_at": "2026-03-13T06:00:00.000Z",
  "updated_at": "2026-03-13T06:00:00.000Z"
}
```

**Error Responses:**
- `403 Forbidden` — owner cannot book their own listing
- `404 Not Found` — listing doesn't exist
- `422 Unprocessable Entity` — validation errors (e.g., end date before start date)

---

#### GET /bookings

List all bookings for the current user (as hirer or listing owner). **Requires authentication.**

**Success Response:** `200 OK`
```json
[
  {
    "id": 1,
    "start_date": "2026-04-01",
    "end_date": "2026-04-07",
    "status": "pending",
    "user_id": 2,
    "rv_listing_id": 1,
    "listing": {
      "id": 1,
      "title": "Luxury Motorhome",
      "location": "Sydney",
      "price_per_day": "150.0"
    },
    "created_at": "2026-03-13T06:00:00.000Z",
    "updated_at": "2026-03-13T06:00:00.000Z"
  }
]
```

---

#### PATCH /bookings/:id/confirm

Confirm a booking. **Requires authentication. Listing owner only.**

**Success Response:** `200 OK`
```json
{
  "id": 1,
  "status": "confirmed",
  "...": "..."
}
```

**Error Response:** `403 Forbidden` — not the listing owner

---

#### PATCH /bookings/:id/reject

Reject a booking. **Requires authentication. Listing owner only.**

**Success Response:** `200 OK`
```json
{
  "id": 1,
  "status": "rejected",
  "...": "..."
}
```

**Error Response:** `403 Forbidden` — not the listing owner

---

### Messages

#### POST /listings/:listing_id/messages

Send a message on a listing. **Requires authentication.**

**Request Body:**
```json
{
  "content": "Is this RV available next week?"
}
```

**Success Response:** `201 Created`
```json
{
  "id": 1,
  "content": "Is this RV available next week?",
  "user_id": 2,
  "rv_listing_id": 1,
  "sender_name": "Jane Doe",
  "created_at": "2026-03-13T06:00:00.000Z"
}
```

**Error Responses:**
- `404 Not Found` — listing doesn't exist
- `422 Unprocessable Entity` — content is blank

---

#### GET /listings/:listing_id/messages

List all messages for a listing. **Requires authentication.**

**Success Response:** `200 OK`
```json
[
  {
    "id": 1,
    "content": "Is this RV available next week?",
    "user_id": 2,
    "rv_listing_id": 1,
    "sender_name": "Jane Doe",
    "created_at": "2026-03-13T06:00:00.000Z"
  },
  {
    "id": 2,
    "content": "Yes it is! Would you like to book?",
    "user_id": 1,
    "rv_listing_id": 1,
    "sender_name": "John Smith",
    "created_at": "2026-03-13T06:01:00.000Z"
  }
]
```

---

## Error Format

All error responses use a consistent format:

```json
{
  "errors": ["Error message here"]
}
```

## HTTP Status Codes

| Code | Meaning |
|---|---|
| 200 | OK |
| 201 | Created |
| 204 | No Content (successful delete) |
| 401 | Unauthorized (missing or invalid token) |
| 403 | Forbidden (not permitted for this resource) |
| 404 | Not Found |
| 422 | Unprocessable Entity (validation errors) |
