//
//  TransactionDetailView.swift
//  LocalMarket
//

import SwiftUI

struct TransactionDetailView: View {
    let transactionId: String
    @State private var transaction: Transaction?
    @State private var isLoading = true
    @State private var error: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Group {
            if let tx = transaction {
                transactionContent(tx)
            } else if isLoading {
                ProgressView()
            } else {
                ContentUnavailableView("Transaction not found", systemImage: "doc.text")
            }
        }
        .navigationTitle("Transaction")
        .navigationBarTitleDisplayMode(.inline)
        .task { await loadTransaction() }
    }

    @ViewBuilder
    private func transactionContent(_ tx: Transaction) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                statusCard(tx)
                listingCard(tx)
                partyCard(tx)
                if let exchange = tx.exchange {
                    exchangeCard(exchange)
                }
                nextActionSection(tx)
            }
            .padding()
        }
    }

    private func statusCard(_ tx: Transaction) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text("Status")
                    .font(.headline)
                Text(tx.status.rawValue.replacingOccurrences(of: "_", with: " "))
                    .font(.title3)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func listingCard(_ tx: Transaction) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text("Listing")
                    .font(.headline)
                Text(tx.listing?.title ?? "—")
                Text(tx.formattedPrice)
                    .font(.headline)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func partyCard(_ tx: Transaction) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text("Buyer / Seller")
                    .font(.headline)
                Text("Buyer trust: \(Int(tx.buyer?.trustScore ?? 0))")
                Text("Seller trust: \(Int(tx.seller?.trustScore ?? 0))")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func exchangeCard(_ exchange: Exchange) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text("Exchange")
                    .font(.headline)
                if let loc = exchange.locationName { Text(loc) }
                if let addr = exchange.address { Text(addr) }
                if let at = exchange.scheduledAt { Text("Scheduled: \(at)") }
                Text("Buyer confirmed: \(exchange.buyerConfirmed == true ? "Yes" : "No")")
                Text("Seller confirmed: \(exchange.sellerConfirmed == true ? "Yes" : "No")")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder
    private func nextActionSection(_ tx: Transaction) -> some View {
        if let action = tx.nextBuyerAction ?? tx.nextSellerAction {
            NavigationLink {
                destinationForAction(tx, action: action)
            } label: {
                Text(action)
                    .frame(maxWidth: .infinity)
                    .padding()
            }
            .buttonStyle(.borderedProminent)
        }
        if tx.status == .fundsReleased {
            NavigationLink("Leave review") {
                ReviewView(transaction: tx)
            }
            .buttonStyle(.borderedProminent)
        }
    }

    @ViewBuilder
    private func destinationForAction(_ tx: Transaction, action: String) -> some View {
        switch action {
        case "Fund escrow":
            EscrowFundingView(transaction: tx)
        case "Schedule exchange":
            ExchangeScheduleView(transaction: tx)
        case "Confirm exchange":
            if let ex = tx.exchange {
                ExchangeConfirmView(exchange: ex, transaction: tx)
            } else {
                Text("Loading exchange…")
            }
        case "Release funds":
            EscrowReleaseView(transaction: tx)
        default:
            EmptyView()
        }
    }

    private func loadTransaction() async {
        isLoading = true
        defer { isLoading = false }
        do {
            transaction = try await ApiClient.shared.fetchTransaction(id: transactionId)
        } catch {
            self.error = error.localizedDescription
        }
    }
}

struct Card<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        content
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 12).fill(.regularMaterial))
    }
}
