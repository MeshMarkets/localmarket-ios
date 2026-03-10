// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "LocalMarket",
    platforms: [.iOS(.v17)],
    dependencies: [
        .package(url: "https://github.com/supabase/supabase-swift.git", from: "2.0.0"),
        .package(url: "https://github.com/stripe/stripe-ios.git", from: "24.0.0")
    ],
    targets: [
        .target(
            name: "LocalMarket",
            dependencies: [
                .product(name: "Supabase", package: "supabase-swift"),
                .product(name: "StripePaymentSheet", package: "stripe-ios")
            ],
            path: "LocalMarket"
        )
    ]
)
