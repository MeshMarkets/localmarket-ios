//
//  SupabaseClient.swift
//  LocalMarket
//

import Foundation
import Supabase

enum SupabaseClientConfig {
    static var client: Supabase.SupabaseClient? {
        guard let url = URL(string: AppConfig.supabaseURL),
              !AppConfig.supabaseURL.isEmpty,
              !AppConfig.supabaseAnonKey.isEmpty else {
            return nil
        }
        return Supabase.SupabaseClient(supabaseURL: url, supabaseKey: AppConfig.supabaseAnonKey)
    }
}
