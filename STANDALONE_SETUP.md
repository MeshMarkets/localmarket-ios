# Standalone Repository Setup

This document describes how to run localmarket-ios as its own repository.

## Prerequisites

- Xcode 15+
- iOS 17+ Simulator or device
- mesh-core API (deployed or local)
- Supabase project
- Stripe account

## Quick Start

1. Open `LocalMarket.xcodeproj` in Xcode
2. Configure API URL, Supabase URL, Supabase Anon Key, Stripe Publishable Key (via xcconfig or build settings)
3. Build and run

## Configuration

Set the following (e.g. via `Config.xcconfig` or Build Settings):

| Setting | Description |
|---------|-------------|
| API_BASE_URL | mesh-core API base URL |
| SUPABASE_URL | Supabase project URL |
| SUPABASE_ANON_KEY | Supabase anon key |
| STRIPE_PUBLISHABLE_KEY | Stripe publishable key |

## Dependencies on Other Repos

- **mesh-core**: API calls
- **Supabase**: Auth, Realtime
- **Stripe**: iOS SDK for payments
