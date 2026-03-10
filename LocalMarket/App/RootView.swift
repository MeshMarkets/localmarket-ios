//
//  RootView.swift
//  LocalMarket
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var auth: AuthService

    var body: some View {
        Group {
            if auth.isLoading {
                ProgressView("Loading…")
            } else if auth.isAuthenticated {
                MainTabView()
            } else {
                AuthView()
            }
        }
        .animation(.easeInOut, value: auth.isAuthenticated)
    }
}
