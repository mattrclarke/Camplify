# RV Marketplace — Product Requirements Document

## 1. Overview

Build a RESTful API using **Ruby on Rails (API mode)** for a two-sided RV rental marketplace. The platform connects **RV owners (lessors)** with **renters (hirers)**, enabling listing management, booking requests, and messaging between parties.

## 2. Goals

- Deliver a clean, well-structured Rails API with proper conventions
- Implement token-based authentication and role-aware authorization
- Provide full CRUD for listings and a booking request workflow (pending → confirmed / rejected)
- Enable messaging between owners and hirers on specific listings
- Demonstrate AI-assisted development through bonus deliverables

## 3. Tech Stack

| Layer | Choice |
|---|---|
| Framework | Ruby on Rails 7+ (API mode) |
| Database | PostgreSQL |
| Auth | JWT (via `jwt` gem) or Devise + `devise-jwt` |
| Testing | RSpec + FactoryBot + Shoulda Matchers |
| Docs | Rswag / Swagger |
| Containerisation | Docker + Docker Compose |
| Frontend (bonus) | React or plain HTML/CSS/JS with TailwindCSS |

## 4. Data Model

### 4.1 User
| Field | Type | Notes |
|---|---|---|
| `name` | string | required |
| `email` | string | required, unique |
| `password_digest` | string | for authentication |

- A User can act as both an owner and a hirer (no separate role field required — determined by context)
- `has_many :rv_listings` (as owner)
- `has_many :bookings` (as hirer)
- `has_many :messages`

### 4.2 RVListing
| Field | Type | Notes |
|---|---|---|
| `title` | string | required |
| `description` | text | required |
| `location` | string | required |
| `price_per_day` | decimal | required, > 0 |
| `user_id` | references | FK → User (owner) |

- `belongs_to :user` (the owner)
- `has_many :bookings, dependent: :destroy`
- `has_many :messages, dependent: :destroy`

### 4.3 Booking
| Field | Type | Notes |
|---|---|---|
| `start_date` | date | required, must be ≥ today |
| `end_date` | date | required, must be > start_date |
| `status` | string | default: `"pending"`, enum: pending / confirmed / rejected |
| `user_id` | references | FK → User (hirer) |
| `rv_listing_id` | references | FK → RVListing |

- `belongs_to :user` (the hirer)
- `belongs_to :rv_listing`
- Hirer cannot be the listing owner
- Check for overlapping confirmed bookings on the same listing

### 4.4 Message
| Field | Type | Notes |
|---|---|---|
| `content` | text | required |
| `user_id` | references | FK → User (sender) |
| `rv_listing_id` | references | FK → RVListing |

- `belongs_to :user`
- `belongs_to :rv_listing`

## 5. API Endpoints

### 5.1 Authentication
| Method | Endpoint | Description |
|---|---|---|
| POST | `/signup` | Register a new user |
| POST | `/login` | Authenticate and receive a JWT |

### 5.2 RV Listings
| Method | Endpoint | Auth | Description |
|---|---|---|---|
| GET | `/listings` | No | List all RV listings |
| GET | `/listings/:id` | No | Show a single listing |
| POST | `/listings` | Yes | Create a listing (owner) |
| PATCH | `/listings/:id` | Yes | Update own listing |
| DELETE | `/listings/:id` | Yes | Delete own listing |

### 5.3 Bookings
| Method | Endpoint | Auth | Description |
|---|---|---|---|
| POST | `/listings/:listing_id/bookings` | Yes | Create a booking request (hirer only, not owner) |
| GET | `/bookings` | Yes | List bookings for current user (as hirer or owner) |
| PATCH | `/bookings/:id/confirm` | Yes | Owner confirms a booking |
| PATCH | `/bookings/:id/reject` | Yes | Owner rejects a booking |

### 5.4 Messages
| Method | Endpoint | Auth | Description |
|---|---|---|---|
| POST | `/listings/:listing_id/messages` | Yes | Send a message on a listing |
| GET | `/listings/:listing_id/messages` | Yes | List messages for a listing |

## 6. Authentication & Authorization Rules

1. **Token-based auth** — JWT issued on login, sent via `Authorization: Bearer <token>` header
2. **Listing ownership** — Only the authenticated owner can create/update/delete their own listings
3. **Booking creation** — Only a logged-in user who is **not** the listing owner can create a booking
4. **Booking management** — Only the listing owner can confirm or reject bookings on their listing
5. **Messages** — Only authenticated users involved with a listing (owner or someone who has interacted) can view/send messages

## 7. Validation Rules

- **User**: name present, email present + unique + valid format, password min 6 chars
- **RVListing**: title present, description present, location present, price_per_day present + numeric + > 0
- **Booking**: start_date present + ≥ today, end_date present + > start_date, no overlapping confirmed bookings
- **Message**: content present

## 8. Response Format

All responses return JSON. Errors use a consistent structure:

```json
{
  "errors": ["Error message here"]
}
```

Successful responses return the resource or collection directly, with appropriate HTTP status codes (200, 201, 204, 401, 403, 404, 422).

## 9. Phases

Development is broken into 6 phases. Detailed task checklists are in the `tasks/` directory:

| Phase | File | Description |
|---|---|---|
| 1 | [`tasks/phase-1-setup.md`](tasks/phase-1-setup.md) | Project scaffolding & configuration |
| 2 | [`tasks/phase-2-models.md`](tasks/phase-2-models.md) | Models, migrations, associations & validations |
| 3 | [`tasks/phase-3-auth.md`](tasks/phase-3-auth.md) | Authentication (JWT signup/login) |
| 4 | [`tasks/phase-4-api-endpoints.md`](tasks/phase-4-api-endpoints.md) | All API endpoints & authorization |
| 5 | [`tasks/phase-5-testing.md`](tasks/phase-5-testing.md) | RSpec test suite (bonus) |
| 6 | [`tasks/phase-6-bonus.md`](tasks/phase-6-bonus.md) | Docs, Docker, Frontend (bonus) |
