//
//  User.swift
//  LocalMarket
//

import Foundation

struct User: Codable, Identifiable {
    let id: String
    let authProviderId: String?
    let email: String?
    let phone: String?
    let profilePhotoUrl: String?
    let city: String?
    let identityVerified: Bool?
    let trustScore: Double?
    let createdAt: String?

    var displayName: String { email ?? "User" }
}
