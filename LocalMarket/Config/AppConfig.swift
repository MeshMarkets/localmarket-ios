//
//  AppConfig.swift
//  LocalMarket
//
//  Project Mesh LocalMarket - Configuration
//

import Foundation

enum AppConfig {
    /// Base URL for the LocalMarket REST API
    static var apiBaseURL: String {
        Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String ?? "http://localhost:3000"
    }

    /// Supabase project URL
    static var supabaseURL: String {
        Bundle.main.object(forInfoDictionaryKey: "SUPABASE_URL") as? String ?? ""
    }

    /// Supabase anon/public key
    static var supabaseAnonKey: String {
        Bundle.main.object(forInfoDictionaryKey: "SUPABASE_ANON_KEY") as? String ?? ""
    }

    /// Stripe publishable key (for Payment Sheet)
    static var stripePublishableKey: String {
        Bundle.main.object(forInfoDictionaryKey: "STRIPE_PUBLISHABLE_KEY") as? String ?? ""
    }
}
