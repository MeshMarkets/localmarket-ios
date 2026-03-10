//
//  ListingFeedView.swift
//  LocalMarket
//

import SwiftUI

struct ListingFeedView: View {
    @StateObject private var service = ListingsService.shared
    @State private var selectedListing: Listing?
    @State private var showFilters = false
    @State private var categoryFilter: String?
    @State private var showCreateListing = false

    var body: some View {
        NavigationStack {
            Group {
                if service.listings.isEmpty && !service.isLoading {
                    emptyState
                } else {
                    feedContent
                }
            }
            .refreshable { await service.loadListings(reset: true) }
            .task { await service.loadListings(reset: true) }
            .navigationTitle("Browse")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showFilters = true } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showCreateListing = true } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .navigationDestination(item: $selectedListing) { listing in
                ListingDetailView(listing: listing)
            }
            .sheet(isPresented: $showCreateListing) {
                CreateListingView()
            }
        }
    }

    private var feedContent: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(service.listings) { listing in
                    ListingCard(listing: listing)
                        .onTapGesture { selectedListing = listing }
                }
                if service.isLoading && !service.listings.isEmpty {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding()
                }
            }
            .padding()
        }
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "No listings yet",
            systemImage: "cart",
            description: Text("Pull to refresh or create your first listing")
        )
    }
}

struct ListingCard: View {
    let listing: Listing

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AsyncImage(url: listing.primaryImageUrl) { phase in
                switch phase {
                case .success(let image): image.resizable().scaledToFill()
                case .failure: Image(systemName: "photo").foregroundStyle(.secondary)
                default: ProgressView()
                }
            }
            .frame(width: 100, height: 100)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(listing.title)
                    .font(.headline)
                    .lineLimit(2)
                Text(listing.formattedPrice)
                    .font(.subheadline.bold())
                if let distance = listing.distanceMeters, distance > 0 {
                    Text(distance < 1000 ? "\(distance)m away" : "\(Double(distance) / 1000, specifier: "%.1f")km away")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Spacer()
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(.regularMaterial))
    }
}

#Preview {
    ListingFeedView()
}
