//
//  LocalMarketApp.swift
//  LocalMarket
//

import SwiftUI

@main
struct LocalMarketApp: App {
    @StateObject private var auth = AuthService.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(auth)
        }
    }
}
