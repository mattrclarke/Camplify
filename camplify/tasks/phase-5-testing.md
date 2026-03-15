# Phase 5: RSpec Test Suite (Bonus)

> Build comprehensive test coverage across models, requests, and authorization logic.

## Tasks

### 5.1 Test Setup
- [x] Configure `rails_helper.rb` with FactoryBot, Shoulda Matchers, DatabaseCleaner
- [x] Create a JWT helper for request specs (generates valid tokens for test users)

### 5.2 Factories
- [x] `spec/factories/users.rb` — valid user with name, email, password
- [x] `spec/factories/rv_listings.rb` — valid listing associated with a user
- [x] `spec/factories/bookings.rb` — valid booking with start/end dates and status
- [x] `spec/factories/messages.rb` — valid message with content

### 5.3 Model Specs
- [x] `spec/models/user_spec.rb`
  - [x] Validates presence of name, email
  - [x] Validates uniqueness of email
  - [x] Validates email format
  - [x] Validates password length
  - [x] Tests associations (has_many rv_listings, bookings, messages)
- [x] `spec/models/rv_listing_spec.rb`
  - [x] Validates presence of title, description, location, price_per_day
  - [x] Validates price_per_day is numeric and > 0
  - [x] Tests associations (belongs_to user, has_many bookings/messages)
- [x] `spec/models/booking_spec.rb`
  - [x] Validates presence of start_date, end_date
  - [x] Validates end_date > start_date
  - [x] Validates status inclusion
  - [x] Tests hirer-cannot-be-owner validation
  - [x] Tests overlapping booking validation
  - [x] Tests associations
- [x] `spec/models/message_spec.rb`
  - [x] Validates presence of content
  - [x] Tests associations

### 5.4 Service Specs
- [x] `spec/services/json_web_token_spec.rb`
  - [x] .encode returns a JWT string with expiration
  - [x] .decode returns payload from valid token
  - [x] .decode returns nil for expired token
  - [x] .decode returns nil for invalid token
  - [x] .decode returns nil for nil token

### 5.5 Request Specs — Authentication
- [x] `spec/requests/authentication_spec.rb`
  - [x] POST /signup — happy path (201 + token)
  - [x] POST /signup — missing fields (422)
  - [x] POST /signup — duplicate email (422)
  - [x] POST /signup — mismatched password confirmation (422)
  - [x] POST /login — valid credentials (200 + token)
  - [x] POST /login — invalid credentials (401)
  - [x] POST /login — non-existent email (401)
  - [x] POST /login — case-insensitive email (200)
  - [x] Authorization — no token (401)
  - [x] Authorization — invalid token (401)
  - [x] Authorization — expired token (401)

### 5.6 Request Specs — Listings
- [x] `spec/requests/listings_spec.rb`
  - [x] GET /listings — returns all listings (200)
  - [x] GET /listings — empty array (200)
  - [x] GET /listings/:id — returns a listing (200)
  - [x] GET /listings/:id — not found (404)
  - [x] POST /listings — authenticated, creates listing (201)
  - [x] POST /listings — unauthenticated (401)
  - [x] POST /listings — invalid params (422)
  - [x] PATCH /listings/:id — owner updates (200)
  - [x] PATCH /listings/:id — invalid params (422)
  - [x] PATCH /listings/:id — non-owner forbidden (403)
  - [x] PATCH /listings/:id — unauthenticated (401)
  - [x] DELETE /listings/:id — owner deletes (204)
  - [x] DELETE /listings/:id — non-owner forbidden (403)
  - [x] DELETE /listings/:id — unauthenticated (401)

### 5.7 Request Specs — Bookings
- [x] `spec/requests/bookings_spec.rb`
  - [x] POST /listings/:id/bookings — hirer creates booking (201)
  - [x] POST /listings/:id/bookings — owner tries to book own listing (403)
  - [x] POST /listings/:id/bookings — invalid dates (422)
  - [x] POST /listings/:id/bookings — unauthenticated (401)
  - [x] POST /listings/:id/bookings — non-existent listing (404)
  - [x] GET /bookings — returns user's bookings as hirer (200)
  - [x] GET /bookings — returns user's bookings as owner (200)
  - [x] GET /bookings — unauthenticated (401)
  - [x] PATCH /bookings/:id/confirm — owner confirms (200)
  - [x] PATCH /bookings/:id/confirm — hirer forbidden (403)
  - [x] PATCH /bookings/:id/confirm — unrelated user forbidden (403)
  - [x] PATCH /bookings/:id/confirm — unauthenticated (401)
  - [x] PATCH /bookings/:id/reject — owner rejects (200)
  - [x] PATCH /bookings/:id/reject — hirer forbidden (403)
  - [x] PATCH /bookings/:id/reject — unauthenticated (401)

### 5.8 Request Specs — Messages
- [x] `spec/requests/messages_spec.rb`
  - [x] POST /listings/:id/messages — authenticated user sends message (201)
  - [x] POST /listings/:id/messages — blank content (422)
  - [x] POST /listings/:id/messages — unauthenticated (401)
  - [x] POST /listings/:id/messages — non-existent listing (404)
  - [x] GET /listings/:id/messages — returns messages with sender names (200)
  - [x] GET /listings/:id/messages — unauthenticated (401)

### 5.9 Run & Verify
- [x] All specs pass (`bundle exec rspec`) — 96 examples, 0 failures

## Acceptance Criteria

- [x] All model specs pass with full validation and association coverage
- [x] All request specs cover happy paths and error/authorization paths
- [x] JWT service specs cover encode/decode edge cases
- [x] `bundle exec rspec` passes with 0 failures
- [x] 96 examples, 0 failures
