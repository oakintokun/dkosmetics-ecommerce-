# DKosmetics — Beauty Studio & Cosmetics

## Project Overview

DKosmetics is a full-stack ecommerce application developed
using Ruby on Rails for the RRC Polytech Full Stack Web
Development program.

The application provides an online beauty storefront where
customers can browse products, manage shopping carts,
create accounts, place orders and complete sandbox payments.

## Technologies Used

- Ruby 4.0.6
- Ruby on Rails 8.1
- PostgreSQL
- ActiveAdmin
- Devise
- Active Storage
- Stripe Checkout
- Bootstrap 5
- SCSS and Dart Sass
- Kaminari
- RuboCop
- Git and GitHub

## Customer Features

- Responsive ecommerce storefront
- Product browsing by category
- Individual product details
- Keyword and category search
- Product pagination
- Sale, new arrival and recently updated filters
- Shopping cart with quantity updates and item removal
- Customer registration and authentication
- Saved customer addresses
- Province-based Canadian sales tax calculations
- Checkout and order invoices
- Stripe sandbox payments
- Customer order history
- Breadcrumb navigation

## Administrative Features

- Secure administrator authentication
- Product and category management
- Product image uploads
- Product tags and many-to-many relationships
- Order and shipping status management
- Provincial tax rate management
- Editable About and Contact pages

## Database

The application uses PostgreSQL and includes relationships
between products, categories, customers, orders, order items,
provinces, tags and product tags.

Seed data includes 24 beauty products with images,
four product categories, product tags and all 13 Canadian
provinces and territories.

## Local Installation

### 1. Clone the repository

    git clone https://github.com/oakintokun/dkosmetics-ecommerce-.git
    cd dkosmetics-ecommerce-

### 2. Install dependencies

    bundle install

### 3. Start PostgreSQL (Ubuntu)

    sudo service postgresql start

Configure PostgreSQL access as required for your environment.

### 4. Configure Rails credentials

A valid Rails master key and encrypted credentials are
required for the existing credentials configuration.
Alternatively, configure your own local Rails credentials.

Stripe test credentials must be configured before testing
payments. Never commit private keys or passwords.

### 5. Prepare the database

    bin/rails db:prepare
    bin/rails db:seed

### 6. Compile stylesheets

    bin/rails dartsass:build

### 7. Start the application

    bin/rails server

Visit http://localhost:3000.

## Administration

The administration dashboard is available at:

    http://localhost:3000/admin

An administrator account must be configured locally.

## Payment Testing

Stripe is used in sandbox mode for demonstration purposes.

Test card: 4242 4242 4242 4242
Expiry: Any future date
CVC: Any valid three-digit test value

No real payments should be processed during testing.

## Code Quality

Run the following commands:

    bundle exec rubocop
    bin/rails zeitwerk:check
    bin/rails db:migrate:status

The development application passed RuboCop with zero
offenses across 99 inspected Ruby files.

## Version Control

Git feature branches and merge commits were used throughout
development to document the implementation of major features.

## Author

Oluwadamilola Akintokun

RRC Polytech
Full Stack Web Development
Ecommerce Project — 2026
