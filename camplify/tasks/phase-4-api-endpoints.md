# Phase 4: API Endpoints & Authorization

> Implement all CRUD endpoints for listings, booking workflow, and messaging with proper authorization.

## Tasks

### 4.1 RV Listings Controller
- [x] Implement `ListingsController`
- [x] `GET /listings` — index (public, no auth required)
  - [x] Returns all listings as JSON
- [x] `GET /listings/:id` — show (public, no auth required)
  - [x] Returns a single listing with associated data
  - [x] Returns 404 if not found
- [x] `POST /listings` — create (authenticated)
  - [x] Creates a listing owned by `@current_user`
  - [x] Returns 201 with the listing on success
  - [x] Returns 422 with errors on validation failure
- [x] `PATCH /listings/:id` — update (authenticated, owner only)
  - [x] Finds listing, verifies `@current_user` is the owner
  - [x] Returns 403 if not the owner
  - [x] Returns 200 with updated listing on success
  - [x] Returns 422 with errors on validation failure
- [x] `DELETE /listings/:id` — destroy (authenticated, owner only)
  - [x] Finds listing, verifies `@current_user` is the owner
  - [x] Returns 403 if not the owner
  - [x] Returns 204 on success

### 4.2 Listings Routes
- [x] Resourceful routes with skip auth for index/show

### 4.3 Bookings Controller
- [x] Implement `BookingsController`
- [x] `POST /listings/:listing_id/bookings` — create (authenticated, hirer only)
  - [x] Finds the listing by `listing_id`
  - [x] Prevents the listing owner from booking their own listing (403)
  - [x] Creates a booking with status `"pending"` for `@current_user`
  - [x] Returns 201 on success, 422 on validation failure
- [x] `GET /bookings` — index (authenticated)
  - [x] Returns bookings where user is the hirer OR the listing owner
  - [x] Include listing details in the response
- [x] `PATCH /bookings/:id/confirm` — confirm (authenticated, listing owner only)
  - [x] Finds booking, verifies `@current_user` owns the associated listing
  - [x] Returns 403 if not the listing owner
  - [x] Updates status to `"confirmed"`, returns 200
- [x] `PATCH /bookings/:id/reject` — reject (authenticated, listing owner only)
  - [x] Finds booking, verifies `@current_user` owns the associated listing
  - [x] Returns 403 if not the listing owner
  - [x] Updates status to `"rejected"`, returns 200

### 4.4 Booking Routes
- [x] Nested create under listings
- [x] Top-level index
- [x] Member routes for confirm/reject

### 4.5 Messages Controller
- [x] Implement `MessagesController`
- [x] `POST /listings/:listing_id/messages` — create (authenticated)
  - [x] Creates a message from `@current_user` on the specified listing
  - [x] Returns 201 on success
- [x] `GET /listings/:listing_id/messages` — index (authenticated)
  - [x] Returns all messages for the listing
  - [x] Include sender info (name) in response

### 4.6 Message Routes
- [x] Nested under listings: index and create

### 4.7 Request Specs
- [x] 15 listing specs (CRUD + auth)
- [x] 16 booking specs (create, index, confirm, reject + auth)
- [x] 6 message specs (create, index + auth)

## Acceptance Criteria

- [x] All endpoints return correct JSON and HTTP status codes
- [x] Authorization is enforced at every protected endpoint
- [x] Listing owner cannot book their own RV
- [x] Only the listing owner can confirm/reject bookings
- [x] Messages can be sent and listed per listing
- [x] 89 total specs, 0 failures
