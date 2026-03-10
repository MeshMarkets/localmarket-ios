//
//  EscrowFundingView.swift
//  LocalMarket
//

import SwiftUI
import StripePaymentSheet

struct EscrowFundingView: View {
    let transaction: Transaction
    @State private var isProcessing = false
    @State private var success = false
    @State private var error: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 24) {
            Text("Fund Escrow")
                .font(.title2.bold())
            Text("Amount: \(transaction.formattedPrice)")
                .font(.title3)
            if let err = error {
                Text(err)
                    .foregroundStyle(.red)
            }
            Button {
                Task { await fundEscrow() }
            } label: {
                if isProcessing {
                    ProgressView()
                } else {
                    Text("Pay with Stripe")
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isProcessing)
        }
        .padding()
        .navigationTitle("Escrow")
        .alert("Payment successful", isPresented: $success) {
            Button("OK") { dismiss() }
        } message: {
            Text("Escrow has been funded. You can now schedule the exchange.")
        }
    }

    private func fundEscrow() async {
        isProcessing = true
        error = nil
        defer { isProcessing = false }

        let publishableKey = AppConfig.stripePublishableKey
        guard !publishableKey.isEmpty else {
            error = "Configure STRIPE_PUBLISHABLE_KEY in Info.plist"
            return
        }

        do {
            let resp = try await ApiClient.shared.createPaymentIntent(transactionId: transaction.id)
            let clientSecret = resp.clientSecret

            await MainActor.run {
                STPAPIClient.shared.publishableKey = publishableKey
                var configuration = PaymentSheet.Configuration()
                configuration.merchantDisplayName = "LocalMarket"

                let paymentSheet = PaymentSheet(
                    paymentIntentClientSecret: clientSecret,
                    configuration: configuration
                )

                guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                      let rootVC = windowScene.windows.first?.rootViewController else {
                    error = "Could not present payment sheet"
                    return
                }
                var topVC = rootVC
                while let presented = topVC.presentedViewController { topVC = presented }

                paymentSheet.present(from: topVC) { result in
                    switch result {
                    case .completed:
                        success = true
                    case .canceled:
                        break
                    case .failed(let err):
                        error = err.localizedDescription
                    }
                }
            }
        } catch {
            self.error = error.localizedDescription
        }
    }
}
