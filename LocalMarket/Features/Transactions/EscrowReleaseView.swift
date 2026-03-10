//
//  EscrowReleaseView.swift
//  LocalMarket
//

import SwiftUI

struct EscrowReleaseView: View {
    let transaction: Transaction
    @State private var isReleasing = false
    @State private var success = false
    @State private var error: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Text("Release Escrow")
                .font(.title2.bold())
            Text("\(transaction.formattedPrice) will be released to the seller.")
            if let err = error {
                Text(err)
                    .foregroundStyle(.red)
            }
            Button {
                Task { await release() }
            } label: {
                if isReleasing {
                    ProgressView()
                } else {
                    Text("Release funds to seller")
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isReleasing)
        }
        .padding()
        .navigationTitle("Release")
        .alert("Funds released", isPresented: $success) {
            Button("OK") { dismiss() }
        } message: {
            Text("The seller has received the payment. You can now leave a review.")
        }
    }

    private func release() async {
        isReleasing = true
        error = nil
        defer { isReleasing = false }
        do {
            _ = try await ApiClient.shared.releaseEscrow(transactionId: transaction.id)
            success = true
        } catch {
            self.error = error.localizedDescription
        }
    }
}
