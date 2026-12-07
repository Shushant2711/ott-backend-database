# OTT Backend Database

A simple MySQL backend for an OTT streaming platform. It covers users, subscription plans, content, watch history and payments.

## What is inside

- 8 tables: USERS, SUBSCRIPTION_PLANS, USER_SUBSCRIPTIONS, CONTENT, GENRES, CONTENT_GENRE, WATCH_HISTORY, PAYMENTS
- Stored procedures for registering users, adding subscriptions, recording watch history and payments
- Functions for total revenue, subscription status and content views
- Views for high rated content, user subscription details and revenue summary
- Queries using JOIN, GROUP BY, HAVING and subqueries

## How to run

1. Install MySQL 8 and MySQL Workbench.
2. Open `OTT_Backend_Simple.sql` in Workbench.
3. Run the whole file from top to bottom.
4. The database `ott_db` will be created with sample data.

Note: If `ott_db` already exists, run `DROP DATABASE ott_db;` first.

## Author

Shushant Gautam
