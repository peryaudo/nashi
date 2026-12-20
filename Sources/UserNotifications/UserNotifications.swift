// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/UserNotifications/FirstAppInventory.md.
@_exported import Foundation
internal import NashiRuntime

@objc(UNUserNotificationCenter)
public class UNUserNotificationCenter: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("UNUserNotificationCenter.init") }

    public class func current() -> UNUserNotificationCenter {
        nashiUnimplemented("UNUserNotificationCenter.current()")
    }

    public weak var delegate: (any UNUserNotificationCenterDelegate)? {
        get { nashiUnimplemented("UNUserNotificationCenter.delegate") }
        set { nashiUnimplemented("UNUserNotificationCenter.delegate") }
    }

    public func getNotificationSettings(completionHandler: @escaping @Sendable (UNNotificationSettings) -> Void) {
        nashiUnimplemented("UNUserNotificationCenter.getNotificationSettings(completionHandler:)")
    }

    public nonisolated(nonsending) func notificationSettings() async -> UNNotificationSettings {
        nashiUnimplemented("UNUserNotificationCenter.notificationSettings()")
    }

    public nonisolated(nonsending) func requestAuthorization(options: UNAuthorizationOptions = []) async throws -> Bool {
        nashiUnimplemented("UNUserNotificationCenter.requestAuthorization(options:)")
    }
}

@objc(UNUserNotificationCenterDelegate)
public protocol UNUserNotificationCenterDelegate: NSObjectProtocol {
    @objc(userNotificationCenter:didReceiveNotificationResponse:withCompletionHandler:)
    optional func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping @Sendable () -> Void)

    @objc(userNotificationCenter:willPresentNotification:withCompletionHandler:)
    optional func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping @Sendable (UNNotificationPresentationOptions) -> Void)
}

@objc(UNNotificationSettings)
public class UNNotificationSettings: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("UNNotificationSettings.init") }

    public var authorizationStatus: UNAuthorizationStatus {
        nashiUnimplemented("UNNotificationSettings.authorizationStatus")
    }
}

public enum UNAuthorizationStatus: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case notDetermined
    case denied
    case authorized
    case provisional
    case ephemeral

    public init?(rawValue: Int) { nashiUnimplemented("UNAuthorizationStatus.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UNAuthorizationStatus.rawValue") }
}

@frozen public struct UNAuthorizationOptions: OptionSet, Sendable, BitwiseCopyable {
    private let storage: UInt

    public init(rawValue: UInt) { nashiUnimplemented("UNAuthorizationOptions.init(rawValue:)") }
    public var rawValue: UInt { nashiUnimplemented("UNAuthorizationOptions.rawValue") }

    public static var sound: UNAuthorizationOptions { nashiUnimplemented("UNAuthorizationOptions.sound") }
    public static var alert: UNAuthorizationOptions { nashiUnimplemented("UNAuthorizationOptions.alert") }
}

@frozen public struct UNNotificationPresentationOptions: OptionSet, Sendable, BitwiseCopyable {
    private let storage: UInt

    public init(rawValue: UInt) { nashiUnimplemented("UNNotificationPresentationOptions.init(rawValue:)") }
    public var rawValue: UInt { nashiUnimplemented("UNNotificationPresentationOptions.rawValue") }

    public static var banner: UNNotificationPresentationOptions { nashiUnimplemented("UNNotificationPresentationOptions.banner") }
    public static var list: UNNotificationPresentationOptions { nashiUnimplemented("UNNotificationPresentationOptions.list") }
    public static var sound: UNNotificationPresentationOptions { nashiUnimplemented("UNNotificationPresentationOptions.sound") }
}

@objc(UNNotification)
public class UNNotification: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("UNNotification.init") }

    public var request: UNNotificationRequest { nashiUnimplemented("UNNotification.request") }
}

@objc(UNNotificationResponse)
public class UNNotificationResponse: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("UNNotificationResponse.init") }

    public var notification: UNNotification { nashiUnimplemented("UNNotificationResponse.notification") }
}

@objc(UNNotificationRequest)
public class UNNotificationRequest: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("UNNotificationRequest.init") }

    public var content: UNNotificationContent { nashiUnimplemented("UNNotificationRequest.content") }
}

@objc(UNNotificationContent)
public class UNNotificationContent: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("UNNotificationContent.init") }

    public var userInfo: [AnyHashable: Any] { nashiUnimplemented("UNNotificationContent.userInfo") }
}

// Swift-defined option sets need a bridge to participate in an Objective-C optional
// requirement. The delivery area will implement the callback's conversion.
@_spi(Nashi) extension UNNotificationPresentationOptions: _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSNumber {
        nashiUnimplemented("UNNotificationPresentationOptions._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout Self?) {
        nashiUnimplemented("UNNotificationPresentationOptions._forceBridgeFromObjectiveC(_:result:)")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout Self?) -> Bool {
        nashiUnimplemented("UNNotificationPresentationOptions._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> Self {
        nashiUnimplemented("UNNotificationPresentationOptions._unconditionallyBridgeFromObjectiveC(_:)")
    }
}
