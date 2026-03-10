//
//  ReviewView.swift
//  LocalMarket
//

import SwiftUI

struct ReviewView: View {
    let transaction: Transaction
    @State private var rating = 5
    @State private var comment = ""
    @State private var isSubmitting = false
    @State private var success = false
    @Environment(\.dismiss) private var dismiss

    private var revieweeId: String {
        // Demo: assume current user is buyer, reviewee is seller
        AuthService.shared.currentUserId == transaction.buyerId
            ? transaction.sellerId
            : transaction.buyerId
    }

    var body: some View {
        Form {
            Section("Your review") {
                Picker("Rating", selection: $rating) {
                    ForEach(1...5, id: \.self) { Text("\($0) ⭐") }
                }
                TextField("Comment (optional)", text: $comment, axis: .vertical)
                    .lineLimit(3...6)
            }
            Section {
                Button("Submit review") {
                    Task { await submit() }
                }
                .disabled(isSubmitting)
            }
        }
        .navigationTitle("Leave Review")
        .alert("Review submitted", isPresented: $success) {
            Button("OK") { dismiss() }
        } message: {
            Text("Thank you for your feedback.")
        }
    }

    private func submit() async {
        isSubmitting = true
        defer { isSubmitting = false }
        do {
            _ = try await ApiClient.shared.createReview(
                transactionId: transaction.id,
                revieweeId: revieweeId,
                rating: rating,
                comment: comment.isEmpty ? nil : comment
            )
            success = true
        } catch {}
    }
}
