//
//  RealtimeService.swift
//  LocalMarket
//
//  Supabase Realtime for notifications. Subscribes to notifications table filtered by user_id.
//

import Foundation
import Supabase

@MainActor
class RealtimeService: ObservableObject {
    static let shared = RealtimeService()

    @Published var unreadCount: Int = 0
    private var channel: RealtimeChannel?
    private var task: Task<Void, Never>?

    private init() {}

    /// Subscribe to notifications for the current user via Supabase Realtime.
    func subscribe(userId: String) {
        unsubscribe()
        guard let supabase = SupabaseClientConfig.client else { return }

        task = Task { @MainActor in
            // Fetch initial unread count
            do {
                let resp = try await ApiClient.shared.listNotifications()
                self.unreadCount = resp.items.filter { $0.readAt == nil }.count
            } catch {
                self.unreadCount = 0
            }

            let ch = supabase.channel("notifications-\(userId)")
            let changes = ch.postgresChange(
                AnyAction.self,
                schema: "public",
                table: "notifications",
                filter: "user_id=eq.\(userId)"
            )

            do {
                try await ch.subscribe()
                channel = ch

                for await change in changes {
                    switch change {
                    case .insert:
                        self.unreadCount += 1
                    case .update:
                        // Decrement when notification is marked as read (main update type)
                        self.unreadCount = max(0, self.unreadCount - 1)
                    case .delete, .select:
                        break
                    }
                }
            } catch {
                // Realtime may not be configured; fail silently
            }
        }
    }

    func unsubscribe() {
        task?.cancel()
        task = nil
        if let ch = channel {
            Task { try? await ch.unsubscribe() }
        }
        channel = nil
        unreadCount = 0
    }
}
