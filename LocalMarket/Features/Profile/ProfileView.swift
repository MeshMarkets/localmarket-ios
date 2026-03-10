//
//  ProfileView.swift
//  LocalMarket
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var auth: AuthService
    @ObservedObject private var realtime = RealtimeService.shared
    @State private var showSignOutConfirm = false

    var body: some View {
        NavigationStack {
            List {
                if let user = auth.currentUser {
                    Section {
                        HStack(spacing: 16) {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 56))
                                .foregroundStyle(.secondary)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.displayName)
                                    .font(.title2.bold())
                                if let trust = user.trustScore {
                                    Text("Trust score: \(Int(trust))")
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }

                    Section {
                        NavigationLink {
                            Text("Edit profile placeholder")
                        } label: {
                            Label("Edit profile", systemImage: "pencil")
                        }
                        NavigationLink {
                            NotificationsView()
                        } label: {
                            Label("Notifications", systemImage: "bell")
                        }
                        .badge(realtime.unreadCount)
                    }
                }

                Section {
                    Button(role: .destructive) {
                        showSignOutConfirm = true
                    } label: {
                        Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                    }
                }
            }
            .navigationTitle("Profile")
            .confirmationDialog("Sign out?", isPresented: $showSignOutConfirm) {
                Button("Sign out", role: .destructive) {
                    Task { try? await auth.signOut() }
                }
            } message: {
                Text("Are you sure you want to sign out?")
            }
        }
    }
}
