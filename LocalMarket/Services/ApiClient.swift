//
//  ApiClient.swift
//  LocalMarket
//

import Foundation

actor ApiClient {
    static let shared = ApiClient()

    private var bearerToken: String?
    private let baseURL: URL
    private let session: URLSession

    private init() {
        self.baseURL = URL(string: AppConfig.apiBaseURL) ?? URL(string: "http://localhost:3000")!
        self.session = URLSession.shared
    }

    func setBearerToken(_ token: String?) {
        bearerToken = token
    }

    func request<T: Decodable>(_ path: String, method: String = "GET", query: [String: String] = [:]) async throws -> T {
        var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false)!
        if !query.isEmpty {
            components.queryItems = query.map { URLQueryItem(name: $0, value: $1) }
        }
        guard let url = components.url else { throw ApiError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let token = bearerToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw ApiError.badResponse
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(T.self, from: data)
    }

    func post<T: Decodable, B: Encodable>(_ path: String, body: B) async throws -> T {
        var request = URLRequest(url: baseURL.appendingPathComponent(path))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = bearerToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        request.httpBody = try encoder.encode(body)

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw ApiError.badResponse
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(T.self, from: data)
    }

    func patch<T: Decodable, B: Encodable>(_ path: String, body: B) async throws -> T {
        var request = URLRequest(url: baseURL.appendingPathComponent(path))
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = bearerToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        request.httpBody = try encoder.encode(body)

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
            throw ApiError.badResponse
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(T.self, from: data)
    }

    // MARK: - Users
    func createOrGetUser(email: String?) async throws -> User {
        struct Dto: Encodable {
            let email: String?
        }
        return try await post("users", body: Dto(email: email))
    }

    // MARK: - Listings
    func fetchListings(limit: Int = 20, offset: Int = 0) async throws -> ListingsResponse {
        try await request("listings", query: ["limit": "\(limit)", "offset": "\(offset)"])
    }

    func fetchListing(id: String) async throws -> Listing {
        try await request("listings/\(id)")
    }

    func searchListings(lat: Double? = nil, lng: Double? = nil, radiusKm: Double? = nil,
                       category: String? = nil, minPrice: Double? = nil, maxPrice: Double? = nil,
                       limit: Int = 20, offset: Int = 0) async throws -> ListingsResponse {
        var query: [String: String] = ["limit": "\(limit)", "offset": "\(offset)"]
        if let lat { query["lat"] = "\(lat)" }
        if let lng { query["lng"] = "\(lng)" }
        if let radiusKm { query["radiusKm"] = "\(radiusKm)" }
        if let category { query["category"] = category }
        if let minPrice { query["minPrice"] = "\(minPrice)" }
        if let maxPrice { query["maxPrice"] = "\(maxPrice)" }
        return try await request("listings/search", query: query)
    }

    // MARK: - Offers
    func submitOffer(listingId: String, offerPrice: Decimal, message: String?) async throws -> Offer {
        struct Dto: Encodable {
            let listingId: String
            let offerPrice: Decimal
            let message: String?
        }
        return try await post("offers", body: Dto(listingId: listingId, offerPrice: offerPrice, message: message))
    }

    func acceptOffer(offerId: String) async throws -> Transaction {
        try await post("offers/\(offerId)/accept", body: EmptyBody())
    }

    // MARK: - Transactions
    func listTransactionsAsBuyer(limit: Int = 20, offset: Int = 0, status: String? = nil) async throws -> TransactionsResponse {
        var q: [String: String] = ["limit": "\(limit)", "offset": "\(offset)"]
        if let status { q["status"] = status }
        return try await request("transactions/my/buyer", query: q)
    }

    func listTransactionsAsSeller(limit: Int = 20, offset: Int = 0, status: String? = nil) async throws -> TransactionsResponse {
        var q: [String: String] = ["limit": "\(limit)", "offset": "\(offset)"]
        if let status { q["status"] = status }
        return try await request("transactions/my/seller", query: q)
    }

    func fetchTransaction(id: String) async throws -> Transaction {
        try await request("transactions/\(id)")
    }

    // MARK: - Escrow
    func createPaymentIntent(transactionId: String) async throws -> PaymentIntentResponse {
        struct Dto: Encodable { let transactionId: String }
        return try await post("escrow/create-payment-intent", body: Dto(transactionId: transactionId))
    }

    func releaseEscrow(transactionId: String) async throws -> EscrowReleaseResponse {
        try await post("escrow/release/\(transactionId)", body: EmptyBody())
    }

    // MARK: - Exchange
    func scheduleExchange(transactionId: String, locationName: String?, address: String?, scheduledAt: String?) async throws -> Exchange {
        struct Dto: Encodable {
            let locationName: String?
            let address: String?
            let scheduledAt: String?
        }
        return try await post("transactions/\(transactionId)/exchange", body: Dto(locationName: locationName, address: address, scheduledAt: scheduledAt))
    }

    func confirmExchange(exchangeId: String) async throws -> Exchange {
        try await patch("exchanges/\(exchangeId)/confirm", body: EmptyBody())
    }

    func fetchExchange(transactionId: String) async throws -> Exchange? {
        try await request("transactions/\(transactionId)/exchange")
    }

    // MARK: - Reviews
    func createReview(transactionId: String, revieweeId: String, rating: Int, comment: String?) async throws -> Review {
        struct Dto: Encodable {
            let revieweeId: String
            let rating: Int
            let comment: String?
        }
        return try await post("transactions/\(transactionId)/reviews", body: Dto(revieweeId: revieweeId, rating: rating, comment: comment))
    }

    // MARK: - Notifications
    func listNotifications(limit: Int = 50, offset: Int = 0) async throws -> NotificationsResponse {
        try await request("notifications", query: ["limit": "\(limit)", "offset": "\(offset)"])
    }

    func markNotificationRead(id: String) async throws {
        let _: EmptyResponse = try await patch("notifications/\(id)/read", body: EmptyBody())
    }
}

private struct EmptyBody: Encodable {}
private struct EmptyResponse: Decodable {}
struct TransactionsResponse: Codable { let transactions: [Transaction]; let total: Int }
struct NotificationsResponse: Codable {
    let items: [AppNotification]
    let total: Int
}
struct EscrowReleaseResponse: Codable { let released: Bool?; let transactionId: String? }

enum ApiError: Error {
    case badResponse
    case invalidURL
}
