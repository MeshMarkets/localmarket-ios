//
//  Transaction.swift
//  LocalMarket
//

import Foundation

struct Transaction: Codable, Identifiable {
    let id: String
    let listingId: String
    let buyerId: String
    let sellerId: String
    let agreedPrice: Decimal
    let currency: String
    let status: TransactionStatus
    let listing: TransactionListing?
    let buyer: UserSummary?
    let seller: UserSummary?
    let escrow: EscrowPayment?
    let exchange: Exchange?
    let createdAt: String?
    let updatedAt: String?

    var formattedPrice: String {
        let nf = NumberFormatter()
        nf.numberStyle = .currency
        nf.currencyCode = currency
        return nf.string(from: NSDecimalNumber(decimal: agreedPrice)) ?? "$\(agreedPrice)"
    }

    var nextBuyerAction: String? {
        switch status {
        case .initiated, .escrowPending: return "Fund escrow"
        case .escrowFunded: return "Schedule exchange"
        case .exchangeScheduled: return "Confirm exchange"
        case .exchangeCompleted: return "Release funds"
        case .fundsReleased: return "Leave review"
        default: return nil
        }
    }

    var nextSellerAction: String? {
        switch status {
        case .escrowFunded: return "Schedule exchange"
        case .exchangeScheduled: return "Confirm exchange"
        case .exchangeCompleted: return "Release funds"
        case .fundsReleased: return "Leave review"
        default: return nil
        }
    }
}

enum TransactionStatus: String, Codable {
    case initiated = "INITIATED"
    case escrowPending = "ESCROW_PENDING"
    case escrowFunded = "ESCROW_FUNDED"
    case exchangeScheduled = "EXCHANGE_SCHEDULED"
    case exchangeCompleted = "EXCHANGE_COMPLETED"
    case fundsReleased = "FUNDS_RELEASED"
    case cancelled = "CANCELLED"
    case disputed = "DISPUTED"
}

struct TransactionListing: Codable {
    let id: String
    let title: String?
    let currency: String?
    let photos: [ListingPhoto]?
}

struct UserSummary: Codable {
    let id: String
    let city: String?
    let trustScore: Double?
}

struct EscrowPayment: Codable {
    let id: String?
    let transactionId: String?
    let stripePaymentIntentId: String?
    let amount: Decimal?
    let escrowStatus: String?
}

struct Exchange: Codable, Identifiable {
    let id: String
    let transactionId: String?
    let locationName: String?
    let address: String?
    let scheduledAt: String?
    let status: String?
    let buyerConfirmed: Bool?
    let sellerConfirmed: Bool?
}

struct Offer: Codable, Identifiable {
    let id: String
    let listingId: String
    let buyerId: String
    let offerPrice: Decimal
    let message: String?
    let status: String
    let listing: TransactionListing?
    let buyer: UserSummary?
}

struct Review: Codable, Identifiable {
    let id: String
    let transactionId: String
    let reviewerId: String
    let revieweeId: String
    let rating: Int
    let comment: String?
}

struct AppNotification: Codable, Identifiable {
    let id: String
    let userId: String
    let type: String
    let readAt: String?
    let createdAt: String?
}

struct PaymentIntentResponse: Codable {
    let clientSecret: String
    let paymentIntentId: String
}
