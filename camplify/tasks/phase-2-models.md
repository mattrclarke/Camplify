# Phase 2: Models, Migrations, Associations & Validations

> Create all database tables and set up the domain models with proper relationships and validation rules.

## Tasks

### 2.1 User Model
- [x] Generate User model with fields: `name:string`, `email:string`, `password_digest:string`
- [x] Add database-level unique index on `email`
- [x] Add `has_secure_password` to User model
- [x] Add validations:
  - [x] `name` — presence
  - [x] `email` — presence, uniqueness (case-insensitive), format
  - [x] `password` — minimum length 6 (on create)
- [x] Add associations:
  - [x] `has_many :rv_listings`
  - [x] `has_many :bookings`
  - [x] `has_many :messages`

### 2.2 RVListing Model
- [x] Generate RVListing model with fields: `title:string`, `description:text`, `location:string`, `price_per_day:decimal{10,2}`, `user:references`
- [x] Add validations:
  - [x] `title` — presence
  - [x] `description` — presence
  - [x] `location` — presence
  - [x] `price_per_day` — presence, numericality (greater than 0)
- [x] Add associations:
  - [x] `belongs_to :user`
  - [x] `has_many :bookings, dependent: :destroy`
  - [x] `has_many :messages, dependent: :destroy`

### 2.3 Booking Model
- [x] Generate Booking model with fields: `start_date:date`, `end_date:date`, `status:string`, `user:references`, `rv_listing:references`
- [x] Set default value for `status` to `"pending"` in the migration
- [x] Add validations:
  - [x] `start_date` — presence
  - [x] `end_date` — presence, must be after `start_date`
  - [x] `status` — inclusion in `%w[pending confirmed rejected]`
  - [x] Custom: hirer cannot be the listing owner
  - [x] Custom: no overlapping confirmed bookings for the same listing
- [x] Add associations:
  - [x] `belongs_to :user` (the hirer)
  - [x] `belongs_to :rv_listing`

### 2.4 Message Model
- [x] Generate Message model with fields: `content:text`, `user:references`, `rv_listing:references`
- [x] Add validations:
  - [x] `content` — presence
- [x] Add associations:
  - [x] `belongs_to :user`
  - [x] `belongs_to :rv_listing`

### 2.5 Run & Verify
- [x] Run `rails db:migrate`
- [x] Verify schema looks correct in `db/schema.rb`
- [x] All 42 model specs pass

## Acceptance Criteria

- [x] All four migrations run cleanly
- [x] `db/schema.rb` contains all tables with correct columns, types, and indices
- [x] Model validations prevent invalid records from being saved
- [x] Associations work (e.g., `user.rv_listings`, `rv_listing.bookings`)
- [x] 42 examples, 0 failures
