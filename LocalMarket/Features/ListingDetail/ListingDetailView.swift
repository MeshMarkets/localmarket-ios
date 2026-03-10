//
//  ListingDetailView.swift
//  LocalMarket
//

import SwiftUI

struct ListingDetailView: View {
    let listing: Listing
    @State private var fullListing: Listing?
    @State private var showOfferSheet = false
    @Environment(\.dismiss) private var dismiss

    var displayListing: Listing { fullListing ?? listing }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                imagesSection
                infoSection
                sellerSection
                descriptionSection
                Spacer(minLength: 80)
            }
        }
        .safeAreaInset(edge: .bottom) {
            offerButton
        }
        .navigationTitle(displayListing.title)
        .navigationBarTitleDisplayMode(.inline)
        .task { fullListing = await ListingsService.shared.loadListing(id: listing.id) }
        .sheet(isPresented: $showOfferSheet) {
            MakeOfferView(listing: displayListing)
            }
    }

    private var imagesSection: some View {
        TabView {
            ForEach(Array((displayListing.photos ?? []).enumerated()), id: \.offset) { _, photo in
                AsyncImage(url: URL(string: photo.imageUrl)) { phase in
                    switch phase {
                    case .success(let img): img.resizable().scaledToFill()
                    case .failure: Image(systemName: "photo").foregroundStyle(.secondary)
                    default: ProgressView()
                    }
                }
                .frame(height: 280)
                .clipped()
            }
            if (displayListing.photos ?? []).isEmpty {
                Image(systemName: "photo")
                    .font(.system(size: 64))
                    .foregroundStyle(.secondary)
                    .frame(height: 280)
                    .frame(maxWidth: .infinity)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .automatic))
        .frame(height: 280)
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(displayListing.formattedPrice)
                .font(.title.bold())
            HStack(spacing: 8) {
                Label(displayListing.category, systemImage: "tag")
                Label(displayListing.condition, systemImage: "checkmark.seal")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal)
    }

    private var sellerSection: some View {
        HStack {
            Image(systemName: "person.circle.fill")
                .font(.title)
            VStack(alignment: .leading, spacing: 2) {
                Text("Seller")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let trust = displayListing.seller?.trustScore {
                    Text("Trust score: \(Int(trust))")
                        .font(.subheadline.bold())
                }
                if let city = displayListing.seller?.city ?? displayListing.city {
                    Text(city)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12).fill(.regularMaterial))
        .padding(.horizontal)
    }

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Description")
                .font(.headline)
            Text(displayListing.description)
                .font(.body)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }

    private var offerButton: some View {
        Button {
            showOfferSheet = true
        } label: {
            Text("Make Offer")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
        }
        .buttonStyle(.borderedProminent)
        .padding()
        .background(.ultraThinMaterial)
    }
}

#Preview {
    NavigationStack {
        ListingDetailView(listing: ListingsService.mockListings[0])
    }
}
