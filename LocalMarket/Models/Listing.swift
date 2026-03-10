//
//  Listing.swift
//  LocalMarket
//

import Foundation

struct Listing: Codable, Identifiable {
    let id: String
    let title: String
    let description: String
    let category: String
    let condition: String
    let price: Decimal
    let currency: String
    let city: String?
    let latitude: Double?
    let longitude: Double?
    let status: String
    let sellerId: String
    let seller: SellerInfo?
    let photos: [ListingPhoto]?
    let distanceMeters: Int?
    let createdAt: String?
    let updatedAt: String?

    var primaryImageUrl: URL? {
        guard let first = photos?.first else { return nil }
        return URL(string: first.imageUrl)
    }

    var formattedPrice: String {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.currencyCode = currency
        return nf.string(from: NSDecimalNumber(decimal: price)) ?? "$\(price)"
    }
}

struct SellerInfo: Codable {
    let id: String
    let city: String?
    let trustScore: Double?
}

struct ListingPhoto: Codable {
    let id: String?
    let imageUrl: String
    let imageOrder: Int?
}

struct ListingsResponse: Codable {
    let listings: [Listing]
    let total: Int
}
