// SPDX-License-Identifier: Apache-2.0

// The nested types of UIApplication and the background task identifier
// (docs/spec/UIKit/UIApplication.md). Declarations without behavior.
import Foundation
internal import NashiRuntime

public struct UIBackgroundTaskIdentifier: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    private let storage: Int
    public init(rawValue: Int) { nashiUnimplemented("UIBackgroundTaskIdentifier.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UIBackgroundTaskIdentifier.rawValue") }
    public static var invalid: Self { nashiUnimplemented("UIBackgroundTaskIdentifier.invalid") }
}

extension UIApplication {
    public struct ExtensionPointIdentifier: RawRepresentable, Hashable, Sendable {
        private let storage: String
        public init(rawValue: String) { nashiUnimplemented("UIApplication.ExtensionPointIdentifier.init(rawValue:)") }
        public var rawValue: String { nashiUnimplemented("UIApplication.ExtensionPointIdentifier.rawValue") }
        public static var keyboard: Self { nashiUnimplemented("UIApplication.ExtensionPointIdentifier.keyboard") }
    }
}

extension UIApplication {
    public struct OpenURLOptionsKey: RawRepresentable, Hashable, Sendable {
        private let storage: String
        public init(rawValue: String) { nashiUnimplemented("UIApplication.OpenURLOptionsKey.init(rawValue:)") }
        public var rawValue: String { nashiUnimplemented("UIApplication.OpenURLOptionsKey.rawValue") }
        public static var sourceApplication: Self { nashiUnimplemented("UIApplication.OpenURLOptionsKey.sourceApplication") }
        public static var annotation: Self { nashiUnimplemented("UIApplication.OpenURLOptionsKey.annotation") }
        public static var openInPlace: Self { nashiUnimplemented("UIApplication.OpenURLOptionsKey.openInPlace") }
        public static var eventAttribution: Self { nashiUnimplemented("UIApplication.OpenURLOptionsKey.eventAttribution") }
    }
}

extension UIApplication.LaunchOptionsKey {
    public static var url: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.url") }
    public static var sourceApplication: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.sourceApplication") }
    public static var annotation: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.annotation") }
    public static var remoteNotification: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.remoteNotification") }
    public static var localNotification: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.localNotification") }
    public static var location: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.location") }
    public static var shortcutItem: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.shortcutItem") }
    public static var userActivityDictionary: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.userActivityDictionary") }
    public static var userActivityType: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.userActivityType") }
    public static var bluetoothCentrals: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.bluetoothCentrals") }
    public static var bluetoothPeripherals: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.bluetoothPeripherals") }
    public static var cloudKitShareMetadata: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.cloudKitShareMetadata") }
    public static var eventAttribution: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.eventAttribution") }
    public static var newsstandDownloads: Self { nashiUnimplemented("UIApplication.LaunchOptionsKey.newsstandDownloads") }
}

/// The delegate's `@objc` methods need a type that bridges.
extension UIApplication.ExtensionPointIdentifier: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSString

    public func _bridgeToObjectiveC() -> NSString {
        rawValue as NSString
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSString, result: inout UIApplication.ExtensionPointIdentifier?) {
        result = Self(rawValue: source as String)
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSString, result: inout UIApplication.ExtensionPointIdentifier?) -> Bool {
        result = Self(rawValue: source as String)
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSString?) -> UIApplication.ExtensionPointIdentifier {
        Self(rawValue: source.map { $0 as String } ?? "")
    }
}

/// The delegate's `@objc` methods need a type that bridges.
extension UIApplication.OpenURLOptionsKey: _ObjectiveCBridgeable {
    public typealias _ObjectiveCType = NSString

    public func _bridgeToObjectiveC() -> NSString {
        rawValue as NSString
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSString, result: inout UIApplication.OpenURLOptionsKey?) {
        result = Self(rawValue: source as String)
    }

    @discardableResult
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSString, result: inout UIApplication.OpenURLOptionsKey?) -> Bool {
        result = Self(rawValue: source as String)
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSString?) -> UIApplication.OpenURLOptionsKey {
        Self(rawValue: source.map { $0 as String } ?? "")
    }
}

extension UIApplication {
    public enum Category: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case webBrowser

        public init?(rawValue: Int) { nashiUnimplemented("UIApplication.Category.init(rawValue:)") }
        public var rawValue: Int { nashiUnimplemented("UIApplication.Category.rawValue") }
    }

    public struct CategoryDefaultError: CustomNSError, Hashable, Sendable {
        public enum Code: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
            case rateLimited

            public init?(rawValue: Int) { nashiUnimplemented("UIApplication.CategoryDefaultError.Code.init(rawValue:)") }
            public var rawValue: Int { nashiUnimplemented("UIApplication.CategoryDefaultError.Code.rawValue") }
        }

        public static var errorDomain: String { nashiUnimplemented("UIApplication.CategoryDefaultError.errorDomain") }
        public static var rateLimited: Code { nashiUnimplemented("UIApplication.CategoryDefaultError.rateLimited") }
        public static var retryAvailableDateErrorKey: String { nashiUnimplemented("UIApplication.CategoryDefaultError.retryAvailableDateErrorKey") }
        public static var statusLastProvidedDateErrorKey: String { nashiUnimplemented("UIApplication.CategoryDefaultError.statusLastProvidedDateErrorKey") }
    }
}
