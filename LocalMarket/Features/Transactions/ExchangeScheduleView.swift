//
//  ExchangeScheduleView.swift
//  LocalMarket
//

import SwiftUI

struct ExchangeScheduleView: View {
    let transaction: Transaction
    @State private var locationName = ""
    @State private var address = ""
    @State private var scheduledDate = Date()
    @State private var isSubmitting = false
    @State private var success = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Form {
            Section("Meeting details") {
                TextField("Location name", text: $locationName)
                TextField("Address", text: $address)
                DatePicker("Scheduled time", selection: $scheduledDate)
            }
            Section {
                Button("Schedule") {
                    Task { await schedule() }
                }
                .disabled(locationName.isEmpty || isSubmitting)
            }
        }
        .navigationTitle("Schedule Exchange")
        .alert("Exchange scheduled", isPresented: $success) {
            Button("OK") { dismiss() }
        } message: {
            Text("Both buyer and seller must confirm the exchange.")
        }
    }

    private func schedule() async {
        isSubmitting = true
        defer { isSubmitting = false }
        let formatter = ISO8601DateFormatter()
        let scheduledAt = formatter.string(from: scheduledDate)
        do {
            _ = try await ApiClient.shared.scheduleExchange(
                transactionId: transaction.id,
                locationName: locationName.isEmpty ? nil : locationName,
                address: address.isEmpty ? nil : address,
                scheduledAt: scheduledAt
            )
            success = true
        } catch {
            // TODO: show error
        }
    }
}
