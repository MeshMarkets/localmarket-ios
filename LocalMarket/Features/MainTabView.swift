//
//  MainTabView.swift
//  LocalMarket
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            ListingFeedView()
                .tabItem { Label("Browse", systemImage: "magnifyingglass") }
                .tag(0)
            MyTransactionsView()
                .tabItem { Label("Transactions", systemImage: "cart") }
                .tag(1)
            MyListingsView()
                .tabItem { Label("My Listings", systemImage: "tray.full") }
                .tag(2)
            ProfileView()
                .tabItem { Label("Profile", systemImage: "person") }
                .tag(3)
        }
    }
}
