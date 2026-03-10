//
//  MyListingsView.swift
//  LocalMarket
//

import SwiftUI

struct MyListingsView: View {
    @State private var listings: [Listing] = []
    @State private var showCreate = false
    @State private var selectedListing: Listing?

    var body: some View {
        NavigationStack {
            Group {
                if listings.isEmpty {
                    ContentUnavailableView(
                        "No listings",
                        systemImage: "tray",
                        description: Text("Create a listing to sell items locally")
                    )
                } else {
                    List(listings) { listing in
                        ListingCard(listing: listing)
                            .onTapGesture { selectedListing = listing }
                    }
                }
            }
            .navigationTitle("My Listings")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showCreate = true } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .sheet(isPresented: $showCreate) {
                CreateListingView()
                    .onDisappear { listings = ListingsService.mockListings.filter { $0.sellerId == "demo-user" } }
            }
            .navigationDestination(item: $selectedListing) { listing in
                ListingDetailView(listing: listing)
            }
            .task {
                // TODO: fetch user's listings
                listings = []
            }
        }
    }
}
