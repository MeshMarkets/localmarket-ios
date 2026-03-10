//
//  AuthView.swift
//  LocalMarket
//

import SwiftUI

struct AuthView: View {
    @EnvironmentObject var auth: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var error: String?
    @State private var showSignUp = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Image(systemName: "cart.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.tint)

                    Text("LocalMarket")
                        .font(.largeTitle.bold())
                    Text("Buy and sell locally")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    if showSignUp {
                        signUpForm
                    } else {
                        signInForm
                    }

                    Button("Demo Sign In") {
                        auth.demoSignIn()
                    }
                    .buttonStyle(.bordered)
                    .padding(.top, 8)
                }
                .padding(24)
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var signInForm: some View {
        VStack(spacing: 16) {
            TextField("Email", text: $email)
                .textContentType(.emailAddress)
                .autocapitalization(.none)
                .textFieldStyle(.roundedBorder)

            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)

            if let error {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            Button("Sign In") {
                Task { await signIn() }
            }
            .buttonStyle(.borderedProminent)
            .disabled(email.isEmpty || password.isEmpty || isLoading)

            Button("Create account") {
                showSignUp = true
                error = nil
            }
            .font(.caption)
        }
        .padding()
    }

    private var signUpForm: some View {
        VStack(spacing: 16) {
            TextField("Email", text: $email)
                .textContentType(.emailAddress)
                .autocapitalization(.none)
                .textFieldStyle(.roundedBorder)

            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)

            if let error {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            Button("Sign Up") {
                Task { await signUp() }
            }
            .buttonStyle(.borderedProminent)
            .disabled(email.isEmpty || password.isEmpty || isLoading)

            Button("Already have an account?") {
                showSignUp = false
                error = nil
            }
            .font(.caption)
        }
        .padding()
    }

    private func signIn() async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            try await auth.signIn(email: email, password: password)
        } catch {
            self.error = error.localizedDescription
        }
    }

    private func signUp() async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        do {
            try await auth.signUp(email: email, password: password)
        } catch {
            self.error = error.localizedDescription
        }
    }
}

#Preview {
    AuthView()
        .environmentObject(AuthService.shared)
}
