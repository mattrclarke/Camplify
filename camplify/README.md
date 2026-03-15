# RV Marketplace API

A RESTful API for a two-sided RV rental marketplace built with **Ruby on Rails 8** (API mode). Connects RV owners with renters — supporting listing management, booking requests, messaging, and JWT authentication.

## Tech Stack

- **Ruby** 3.2.2 / **Rails** 8.0.3
- **PostgreSQL** 16
- **JWT** for token-based authentication
- **RSpec** with FactoryBot, Shoulda Matchers, Faker

## Getting Started

### Prerequisites

- Ruby 3.2+
- PostgreSQL 16+
- Bundler

### Setup

```bash
bundle install
rails db:create db:migrate db:seed
rails server
```

The API runs at `http://localhost:3000`. Seed data creates 2 demo users and 6 listings.

**Demo credentials:**
- Owner: `owner@example.com` / `password123`
- Hirer: `hirer@example.com` / `password123`

### Running Tests

```bash
bundle exec rspec
```

96 examples, 0 failures — covering models, services, and request specs.

### Docker

```bash
docker compose up --build
```

Runs the Rails API (port 3000) and PostgreSQL.

### Frontend

Open `frontend/index.html` in a browser while the API is running. Displays all RV listings with login/signup functionality.

## API Endpoints

See [API_DOCUMENTATION.md](API_DOCUMENTATION.md) for full details.

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| POST | `/signup` | No | Register a new user |
| POST | `/login` | No | Log in and receive JWT |
| GET | `/listings` | No | List all RV listings |
| GET | `/listings/:id` | No | Show a single listing |
| POST | `/listings` | Yes | Create a listing |
| PATCH | `/listings/:id` | Yes | Update own listing |
| DELETE | `/listings/:id` | Yes | Delete own listing |
| POST | `/listings/:id/bookings` | Yes | Book a listing (hirer only) |
| GET | `/bookings` | Yes | List user's bookings |
| PATCH | `/bookings/:id/confirm` | Yes | Owner confirms booking |
| PATCH | `/bookings/:id/reject` | Yes | Owner rejects booking |
| POST | `/listings/:id/messages` | Yes | Send a message on listing |
| GET | `/listings/:id/messages` | Yes | List messages for listing |

## Project Structure

```
app/
├── controllers/
│   ├── application_controller.rb    # JWT authorize_request
│   ├── authentication_controller.rb # signup / login
│   ├── listings_controller.rb       # CRUD + owner authorization
│   ├── bookings_controller.rb       # create, confirm, reject
│   └── messages_controller.rb       # create, index
├── models/
│   ├── user.rb         # has_secure_password, associations
│   ├── rv_listing.rb   # belongs_to user, validations
│   ├── booking.rb      # status enum, overlap validation
│   └── message.rb      # belongs_to user + listing
└── services/
    └── json_web_token.rb  # JWT encode/decode
```
