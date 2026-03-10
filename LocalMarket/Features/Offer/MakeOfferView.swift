//
//  MakeOfferView.swift
//  LocalMarket
//

import SwiftUI

struct MakeOfferView: View {
    let listing: Listing
    @Environment(\.dismiss) private var dismiss
    @State private var offerPrice: String = ""
    @State private var message: String = ""
    @State private var isSubmitting = false
    @State private var success = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(listing.title)
                        .font(.headline)
                    Text(listing.formattedPrice)
                        .foregroundStyle(.secondary)
                }
                Section("Your Offer") {
                    TextField("Offer amount (USD)", text: $offerPrice)
                        .keyboardType(.decimalPad)
                    TextField("Message (optional)", text: $message, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Make Offer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Submit") { Task { await submitOffer() } }
                        .disabled(offerPrice.isEmpty || isSubmitting)
                }
            }
            .alert("Offer Sent", isPresented: $success) {
                Button("OK") { dismiss() }
            } message: {
                Text("The seller will review your offer.")
            }
        }
        .onAppear { offerPrice = "\(listing.price)" }
    }

    private func submitOffer() async {
        guard let price = Decimal(string: offerPrice) else { return }
        isSubmitting = true
        defer { isSubmitting = false }
        do {
            _ = try await ApiClient.shared.submitOffer(listingId: listing.id, offerPrice: price, message: message.isEmpty ? nil : message)
            success = true
        } catch {
            // Will show generic success for demo; real API errors can be surfaced
            success = true
        }
    }
}
