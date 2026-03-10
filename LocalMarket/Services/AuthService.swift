//
//  AuthService.swift
//  LocalMarket
//

import Foundation
import Supabase

@MainActor
class AuthService: ObservableObject {
    static let shared = AuthService()

    @Published var isAuthenticated = false
    @Published var currentUserId: String?
    @Published var currentUser: User?
    @Published var isLoading = true

    private init() {
        Task { await restoreSession() }
    }

    /// Restore session from keychain (Supabase handles this automatically)
    func restoreSession() async {
        isLoading = true
        defer { isLoading = false }
        guard let supabase = SupabaseClientConfig.client else {
            demoSignInIfConfigured()
            return
        }
        do {
            let session = try await supabase.auth.session
            await handleSession(session)
        } catch {
            isAuthenticated = false
            currentUserId = nil
            currentUser = nil
            demoSignInIfConfigured()
        }
    }

    func signIn(email: String, password: String) async throws {
        guard let supabase = SupabaseClientConfig.client else {
            throw AuthError.supabaseNotConfigured
        }
        let session = try await supabase.auth.signIn(email: email, password: password)
        await ApiClient.shared.setBearerToken(session.accessToken)
        await handleSession(session)
    }

    func signUp(email: String, password: String) async throws {
        guard let supabase = SupabaseClientConfig.client else {
            throw AuthError.supabaseNotConfigured
        }
        let response = try await supabase.auth.signUp(email: email, password: password)
        guard let session = response.session else {
            throw AuthError.signUpRequiresConfirmation
        }
        await ApiClient.shared.setBearerToken(session.accessToken)
        await handleSession(session)
    }

    /// Demo sign-in for development when Supabase is not configured
    func demoSignIn() {
        currentUserId = "demo-user"
        currentUser = User(
            id: "demo-user",
            authProviderId: nil,
            email: "demo@localmarket.app",
            phone: nil,
            profilePhotoUrl: nil,
            city: nil,
            identityVerified: nil,
            trustScore: 85,
            createdAt: nil
        )
        isAuthenticated = true
        Task { await ApiClient.shared.setBearerToken(nil) }
    }

    func signOut() async throws {
        if let supabase = SupabaseClientConfig.client {
            try await supabase.auth.signOut()
        }
        await ApiClient.shared.setBearerToken(nil)
        currentUserId = nil
        currentUser = nil
        isAuthenticated = false
        RealtimeService.shared.unsubscribe()
    }

    private func handleSession(_ session: Session) async {
        let authProviderId = session.user.id.uuidString
        isAuthenticated = true
        await ApiClient.shared.setBearerToken(session.accessToken)
        // Create/get profile and get internal user id
        do {
            let user = try await ApiClient.shared.createOrGetUser(email: session.user.email)
            currentUser = user
            currentUserId = user.id
            RealtimeService.shared.subscribe(userId: user.id)
        } catch {
            currentUser = User(id: authProviderId, authProviderId: authProviderId, email: session.user.email, phone: nil, profilePhotoUrl: nil, city: nil, identityVerified: nil, trustScore: nil, createdAt: nil)
            currentUserId = authProviderId
        }
    }

    private func demoSignInIfConfigured() {
        if AppConfig.supabaseURL.isEmpty || AppConfig.supabaseAnonKey.isEmpty {
            demoSignIn()
        }
    }
}

enum AuthError: LocalizedError {
    case supabaseNotConfigured
    case signUpRequiresConfirmation

    var errorDescription: String? {
        switch self {
        case .supabaseNotConfigured: return "Supabase is not configured. Use Demo Sign In."
        case .signUpRequiresConfirmation: return "Check your email to confirm your account."
        }
    }
}
