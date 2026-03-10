//
//  ExchangeConfirmView.swift
//  LocalMarket
//

import SwiftUI

struct ExchangeConfirmView: View {
    let exchange: Exchange
    let transaction: Transaction
    @State private var isSubmitting = false
    @State private var success = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Text("Confirm Exchange")
                .font(.title2.bold())
            if let loc = exchange.locationName {
                Text(loc)
            }
            if let at = exchange.scheduledAt {
                Text("Scheduled: \(at)")
            }
            Button {
                Task { await confirm() }
            } label: {
                if isSubmitting {
                    ProgressView()
                } else {
                    Text("I've completed the exchange")
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isSubmitting)
        }
        .padding()
        .navigationTitle("Confirm")
        .alert("Confirmed", isPresented: $success) {
            Button("OK") { dismiss() }
        } message: {
            Text("When both parties confirm, funds can be released.")
        }
    }

    private func confirm() async {
        isSubmitting = true
        defer { isSubmitting = false }
        do {
            _ = try await ApiClient.shared.confirmExchange(exchangeId: exchange.id)
            success = true
        } catch {}
    }
}
