# Commerce Platform

Rails 8.1 commerce application. Scent Vault Fragrances is its first store, with a dedicated initial deployment.

## Plan

1. **Foundation:** Rails, PostgreSQL, Hotwire, store resolution, tenant-scoped catalog data, and a responsive storefront shell.
2. **Commerce:** Product options and variants, bundles, collections, cart, coupons, shipping rules, checkout, and order lifecycle.
3. **Merchant control:** Store-scoped authentication and admin screens for catalog, merchandising, page templates across every storefront page type, related products, settings, and orders.
4. **Launch readiness:** Payment and courier adapters, notifications, media storage, security and tenant-isolation tests, performance checks, and a dedicated Scent Vault deployment.
5. **Platform expansion:** Separate shared deployment, merchant onboarding, platform administration, plans, and eventually dedicated-tenant migration.

The reviewed PRD takes precedence where the two drafts differ. Gateway, courier, domain, and final shipping prices require business decisions before production launch.

## Local setup

Requirements: Ruby 3.4.3, PostgreSQL, Redis, and Bundler.

```sh
rvm use 3.4.3
bundle install
bin/rails db:prepare
bin/rails server
```

Open http://localhost:3000.

Run `bundle exec sidekiq` in a second terminal when working with background jobs. The app includes Devise, pg_search, and Faraday for the upcoming account, search, and courier workflows.

The seed catalog contains illustrative products and prices for development only.
