//
//  MyTransactionsView.swift
//  LocalMarket
//

import SwiftUI

struct MyTransactionsView: View {
    @State private var asBuyer: [Transaction] = []
    @State private var asSeller: [Transaction] = []
    @State private var isLoading = true
    @State private var selectedTransactionId: String?
    @State private var segment = 0

    var body: some View {
        NavigationStack {
            VStack {
                Picker("Role", selection: $segment) {
                    Text("As Buyer").tag(0)
                    Text("As Seller").tag(1)
                }
                .pickerStyle(.segmented)
                .padding()

                if isLoading {
                    Spacer()
                    ProgressView()
                } else {
                    let list = segment == 0 ? asBuyer : asSeller
                    if list.isEmpty {
                        ContentUnavailableView(
                            "No transactions",
                            systemImage: "cart",
                            description: Text("Your transactions will appear here")
                        )
                    } else {
                        List(list) { tx in
                            TransactionRow(transaction: tx)
                                .onTapGesture { selectedTransactionId = tx.id }
                        }
                    }
                }
            }
            .navigationTitle("Transactions")
            .navigationDestination(item: $selectedTransactionId) { id in
                TransactionDetailView(transactionId: id)
            }
            .task { await load() }
            .refreshable { await load() }
        }
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let buyer = try await ApiClient.shared.listTransactionsAsBuyer()
            let seller = try await ApiClient.shared.listTransactionsAsSeller()
            asBuyer = buyer.transactions
            asSeller = seller.transactions
        } catch {
            asBuyer = []
            asSeller = []
        }
    }
}

struct TransactionRow: View {
    let transaction: Transaction

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.listing?.title ?? "Transaction")
                    .font(.headline)
                Text(transaction.formattedPrice)
                Text(transaction.status.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

