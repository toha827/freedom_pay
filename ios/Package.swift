// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "freedom_pay",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(
            name: "freedom-pay",
            targets: ["freedom_pay"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/freedompay-global/merchant-sdk-ios.git", from: "1.0.0")
    ],
    targets: [
        .target(
            name: "freedom_pay",
            dependencies: [
                .product(name: "FreedomPaymentSdk", package: "merchant-sdk-ios")
            ],
            path: "Classes"
        )
    ]
)
