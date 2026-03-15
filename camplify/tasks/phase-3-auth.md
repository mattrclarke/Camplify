# Phase 3: Authentication (JWT)

> Implement token-based authentication so users can sign up, log in, and access protected endpoints.

## Tasks

### 3.1 JWT Utility
- [x] Create `app/services/json_web_token.rb` with:
  - [x] `.encode(payload, exp)` — encodes a payload with an expiration (default 24 hours)
  - [x] `.decode(token)` — decodes and returns the payload, handles expired/invalid tokens

### 3.2 Authentication Controller
- [x] Create `AuthenticationController` with:
  - [x] `POST /signup` action:
    - [x] Accepts `name`, `email`, `password`, `password_confirmation`
    - [x] Creates a new User
    - [x] Returns a JWT token + user data (201) on success
    - [x] Returns validation errors (422) on failure
  - [x] `POST /login` action:
    - [x] Accepts `email`, `password`
    - [x] Authenticates via `User.find_by(email:)&.authenticate(password)`
    - [x] Returns a JWT token + user data (200) on success
    - [x] Returns "Invalid credentials" (401) on failure

### 3.3 Current User Helper
- [x] Add `authorize_request` method to `ApplicationController`:
  - [x] Reads `Authorization` header, extracts Bearer token
  - [x] Decodes the JWT, finds the User by `user_id` in payload
  - [x] Sets `@current_user`
  - [x] Returns 401 with error message if token is missing, expired, or invalid
- [x] Add `before_action :authorize_request` as a skippable default

### 3.4 Routes
- [x] Add `post '/signup', to: 'authentication#signup'`
- [x] Add `post '/login', to: 'authentication#login'`
- [x] Add all resource routes (listings, bookings, messages) with stub controllers

### 3.5 Verify
- [x] 12 request specs covering signup, login, and authorization
- [x] Case-insensitive email login
- [x] Expired token returns 401
- [x] Invalid token returns 401

## Acceptance Criteria

- [x] `POST /signup` creates a user and returns a JWT
- [x] `POST /login` authenticates and returns a JWT
- [x] Protected endpoints return 401 without a valid token
- [x] `@current_user` is available in all authenticated controllers
- [x] 54 total specs, 0 failures
