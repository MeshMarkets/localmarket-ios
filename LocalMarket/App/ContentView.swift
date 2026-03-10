//
//  ContentView.swift
//  LocalMarket
//
//  Legacy placeholder – app uses RootView + MainTabView
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        RootView()
            .environmentObject(AuthService.shared)
    }
}

#Preview {
    ContentView()
}
