//
//  ListingsService.swift
//  LocalMarket
//

import Foundation

@MainActor
class ListingsService: ObservableObject {
    static let shared = ListingsService()

    @Published var listings: [Listing] = []
    @Published var total: Int = 0
    @Published var isLoading = false
    @Published var error: String?

    private var currentOffset = 0
    private let pageSize = 20

    func loadListings(reset: Bool = false) async {
        if reset { currentOffset = 0 }
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            let resp = try await ApiClient.shared.fetchListings(limit: pageSize, offset: currentOffset)
            if reset {
                listings = resp.listings
            } else {
                listings.append(contentsOf: resp.listings)
            }
            total = resp.total
            currentOffset += resp.listings.count
        } catch {
            self.error = error.localizedDescription
            if reset { listings = Self.mockListings }
        }
    }

    func loadListing(id: String) async -> Listing? {
        do {
            return try await ApiClient.shared.fetchListing(id: id)
        } catch {
            return Self.mockListings.first { $0.id == id } ?? Self.mockListings.first
        }
    }

    static var mockListings: [Listing] {
        [
            Listing(
                id: "1", title: "Vintage Coffee Table",
                description: "Solid oak, great condition.",
                category: "Furniture", condition: "Good",
                price: 75, currency: "USD",
                city: "Brooklyn", latitude: nil, longitude: nil,
                status: "ACTIVE", sellerId: "s1",
                seller: SellerInfo(id: "s1", city: "Brooklyn", trustScore: 92),
                photos: [ListingPhoto(id: nil, imageUrl: "https://picsum.photos/400/300?random=1", imageOrder: 0)],
                distanceMeters: 1200, createdAt: nil, updatedAt: nil
            ),
            Listing(
                id: "2", title: "Mountain Bike",
                description: "21 speed, barely used.",
                category: "Sports", condition: "Like New",
                price: 220, currency: "USD",
                city: "Manhattan", latitude: nil, longitude: nil,
                status: "ACTIVE", sellerId: "s2",
                seller: SellerInfo(id: "s2", city: "Manhattan", trustScore: 88),
                photos: [ListingPhoto(id: nil, imageUrl: "https://picsum.photos/400/300?random=2", imageOrder: 0)],
                distanceMeters: 3400, createdAt: nil, updatedAt: nil
            ),
            Listing(
                id: "3", title: "Stand Mixer",
                description: "KitchenAid 5qt, includes attachments.",
                category: "Electronics", condition: "Good",
                price: 150, currency: "USD",
                city: "Queens", latitude: nil, longitude: nil,
                status: "ACTIVE", sellerId: "s3",
                seller: SellerInfo(id: "s3", city: "Queens", trustScore: 95),
                photos: [ListingPhoto(id: nil, imageUrl: "https://picsum.photos/400/300?random=3", imageOrder: 0)],
                distanceMeters: 5200, createdAt: nil, updatedAt: nil
            ),
        ]
    }
}
