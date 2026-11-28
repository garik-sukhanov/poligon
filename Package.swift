// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Poligon",
    platforms: [.macOS(.v14)],
    dependencies: [
        // Руль: подключение, режим 900°, педали, кнопки, отдача.
        .package(url: "https://github.com/garik-sukhanov/baranka.git", from: "1.0.0"),
    ],
    targets: [
        .executableTarget(
            name: "Poligon",
            dependencies: [.product(name: "WheelKit", package: "baranka")],
            path: "Sources/Poligon",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "PoligonTests",
            dependencies: ["Poligon"],
            path: "Tests/PoligonTests",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
