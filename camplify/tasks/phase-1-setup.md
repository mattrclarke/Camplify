# Phase 1: Project Setup & Configuration

> Scaffold the Rails API app, configure the database, and install core dependencies.

## Tasks

- [x] Initialize a new Rails 8+ API-only application (`rails new . --api -d postgresql`)
- [x] Configure `database.yml` for local PostgreSQL development
- [x] Create the development and test databases (`rails db:create`)
- [x] Add core gems to `Gemfile`:
  - [x] `jwt` — for token-based authentication
  - [x] `bcrypt` — for password hashing (`has_secure_password`)
  - [x] `rack-cors` — for CORS support (needed if frontend bonus is attempted)
- [x] Add test/dev gems:
  - [x] `rspec-rails`
  - [x] `factory_bot_rails`
  - [x] `shoulda-matchers`
  - [x] `faker`
  - [x] `database_cleaner-active_record`
- [x] Run `bundle install`
- [x] Run `rails generate rspec:install` to set up RSpec
- [x] Configure `cors.rb` initializer to allow all origins in development
- [x] Verify the app boots cleanly (`rails server` starts without errors)
- [x] Initialize a Git repository and create the initial commit

## Acceptance Criteria

- [x] `rails server` starts without errors
- [x] `rspec` runs (0 examples, 0 failures)
- [x] PostgreSQL databases exist for development and test
- [x] Git repo initialized with clean first commit
