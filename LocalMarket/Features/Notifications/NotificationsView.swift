//
//  NotificationsView.swift
//  LocalMarket
//
//  Lists notifications. Realtime updates via Supabase Realtime (see RealtimeService).
//

import SwiftUI

struct NotificationsView: View {
    @State private var items: [AppNotification] = []
    @State private var readIds: Set<String> = []
    @State private var isLoading = true
    @State private var total = 0

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
            } else if items.isEmpty {
                ContentUnavailableView("No notifications", systemImage: "bell")
            } else {
                List(items) { item in
                    NotificationRow(
                        notification: item,
                        isRead: readIds.contains(item.id) || item.readAt != nil
                    ) {
                        await markAsRead(id: item.id)
                    }
                }
            }
        }
        .navigationTitle("Notifications")
        .task { await load() }
        .refreshable { await load() }
        .onChange(of: items) { _, newItems in
            readIds.formUnion(newItems.filter { $0.readAt != nil }.map(\.id))
        }
    }

    private func markAsRead(id: String) async {
        readIds.insert(id)
        try? await ApiClient.shared.markNotificationRead(id: id)
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let resp = try await ApiClient.shared.listNotifications()
            items = resp.items
            total = resp.total
            readIds.formUnion(items.filter { $0.readAt != nil }.map(\.id))
        } catch {
            items = []
        }
    }
}

struct NotificationRow: View {
    let notification: AppNotification
    let isRead: Bool
    let onMarkRead: () async -> Void

    var body: some View {
        HStack {
            Image(systemName: "bell.fill")
                .foregroundStyle(isRead ? .secondary : .blue)
            VStack(alignment: .leading, spacing: 2) {
                Text(notification.type)
                    .font(.headline)
                if let createdAt = notification.createdAt {
                    Text(createdAt)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if !isRead {
                Button("Mark read") {
                    Task { await onMarkRead() }
                }
                .font(.caption)
                .foregroundStyle(.orange)
            }
        }
    }
}
