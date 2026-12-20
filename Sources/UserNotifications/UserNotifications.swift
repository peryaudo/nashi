// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/UserNotifications/FirstAppInventory.md and docs/spec/UserNotifications/Center.md.
@_exported import Foundation
internal import Dispatch
internal import NashiRuntime

@objc(UNUserNotificationCenter)
public class UNUserNotificationCenter: NSObject {
    private nonisolated(unsafe) static let shared = UNUserNotificationCenter(fresh: ())
    private static let responseQueue = DispatchQueue(label: "org.nashi.UNUserNotificationCenter.responses")
    private let lock = NSLock()
    private weak var storedDelegate: (any UNUserNotificationCenterDelegate)?
    private var pendingAuthorization: [@Sendable (Bool, (any Error)?) -> Void] = []

    private init(fresh: Void) { super.init() }

    public class func current() -> UNUserNotificationCenter {
        shared
    }

    public weak var delegate: (any UNUserNotificationCenterDelegate)? {
        get {
            lock.lock()
            defer { lock.unlock() }
            return storedDelegate
        }
        set {
            lock.lock()
            storedDelegate = newValue
            lock.unlock()
        }
    }

    public func getNotificationSettings(completionHandler: @escaping @Sendable (UNNotificationSettings) -> Void) {
        Self.responseQueue.async {
            completionHandler(FreshNotificationSettings(fresh: ()))
        }
    }

    public nonisolated(nonsending) func notificationSettings() async -> UNNotificationSettings {
        await withCheckedContinuation { continuation in
            Self.responseQueue.async {
                continuation.resume(returning: FreshNotificationSettings(fresh: ()))
            }
        }
    }

    public nonisolated(nonsending) func requestAuthorization(options: UNAuthorizationOptions = []) async throws -> Bool {
        try await withCheckedThrowingContinuation { continuation in
            requestAuthorization(options: options) { granted, error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume(returning: granted)
                }
            }
        }
    }

    public func requestAuthorization(options: UNAuthorizationOptions = [], completionHandler: @escaping @Sendable (Bool, (any Error)?) -> Void) {
        if options.isEmpty {
            Self.responseQueue.async {
                completionHandler(false, nil)
            }
            return
        }
        guard options == [.alert, .sound] else {
            nashiUnimplemented("UNUserNotificationCenter.requestAuthorization(options:completionHandler:)")
        }
        lock.lock()
        pendingAuthorization.append(completionHandler)
        lock.unlock()
    }

    public var supportsContentExtensions: Bool {
        nashiUnimplemented("UNUserNotificationCenter.supportsContentExtensions")
    }

    public func setBadgeCount(_ newBadgeCount: Int, withCompletionHandler completionHandler: (@Sendable ((any Error)?) -> Void)? = nil) {
        nashiUnimplemented("UNUserNotificationCenter.setBadgeCount(_:withCompletionHandler:)")
    }

    public nonisolated(nonsending) func setBadgeCount(_ newBadgeCount: Int) async throws {
        nashiUnimplemented("UNUserNotificationCenter.setBadgeCount(_:)")
    }

    public func add(_ request: UNNotificationRequest, withCompletionHandler completionHandler: (@Sendable ((any Error)?) -> Void)? = nil) {
        nashiUnimplemented("UNUserNotificationCenter.add(_:withCompletionHandler:)")
    }

    public nonisolated(nonsending) func add(_ request: UNNotificationRequest) async throws {
        nashiUnimplemented("UNUserNotificationCenter.add(_:)")
    }

    public func getPendingNotificationRequests(completionHandler: @escaping @Sendable ([UNNotificationRequest]) -> Void) {
        nashiUnimplemented("UNUserNotificationCenter.getPendingNotificationRequests(completionHandler:)")
    }

    public nonisolated(nonsending) func pendingNotificationRequests() async -> [UNNotificationRequest] {
        nashiUnimplemented("UNUserNotificationCenter.pendingNotificationRequests()")
    }

    public func removePendingNotificationRequests(withIdentifiers identifiers: [String]) {
        nashiUnimplemented("UNUserNotificationCenter.removePendingNotificationRequests(withIdentifiers:)")
    }

    public func removeAllPendingNotificationRequests() {
        nashiUnimplemented("UNUserNotificationCenter.removeAllPendingNotificationRequests()")
    }

    public func getDeliveredNotifications(completionHandler: @escaping @Sendable ([UNNotification]) -> Void) {
        nashiUnimplemented("UNUserNotificationCenter.getDeliveredNotifications(completionHandler:)")
    }

    public nonisolated(nonsending) func deliveredNotifications() async -> [UNNotification] {
        nashiUnimplemented("UNUserNotificationCenter.deliveredNotifications()")
    }

    public func removeDeliveredNotifications(withIdentifiers identifiers: [String]) {
        nashiUnimplemented("UNUserNotificationCenter.removeDeliveredNotifications(withIdentifiers:)")
    }

    public func removeAllDeliveredNotifications() {
        nashiUnimplemented("UNUserNotificationCenter.removeAllDeliveredNotifications()")
    }

    public func setNotificationCategories(_ categories: Set<UNNotificationCategory>) {
        nashiUnimplemented("UNUserNotificationCenter.setNotificationCategories(_:)")
    }

    public func getNotificationCategories(completionHandler: @escaping @Sendable (Set<UNNotificationCategory>) -> Void) {
        nashiUnimplemented("UNUserNotificationCenter.getNotificationCategories(completionHandler:)")
    }

    public nonisolated(nonsending) func notificationCategories() async -> Set<UNNotificationCategory> {
        nashiUnimplemented("UNUserNotificationCenter.notificationCategories()")
    }
}

@objc(UNUserNotificationCenterDelegate)
public protocol UNUserNotificationCenterDelegate: NSObjectProtocol {
    @objc(userNotificationCenter:didReceiveNotificationResponse:withCompletionHandler:)
    optional func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping @Sendable () -> Void)

    @objc(userNotificationCenter:willPresentNotification:withCompletionHandler:)
    optional func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping @Sendable (UNNotificationPresentationOptions) -> Void)

    @objc
    optional func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async

    @objc
    optional func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions

    @objc(userNotificationCenter:openSettingsForNotification:)
    optional func userNotificationCenter(_ center: UNUserNotificationCenter, openSettingsFor notification: UNNotification?)
}

@objc(UNNotificationSettings)
public class UNNotificationSettings: NSObject, NSCopying, NSSecureCoding {
    fileprivate init(fresh: Void) { super.init() }

    public var authorizationStatus: UNAuthorizationStatus {
        .notDetermined
    }

    public var notificationCenterSetting: UNNotificationSetting {
        .notSupported
    }

    public var lockScreenSetting: UNNotificationSetting {
        .notSupported
    }

    public var carPlaySetting: UNNotificationSetting {
        .notSupported
    }

    public var alertSetting: UNNotificationSetting {
        .notSupported
    }

    public var badgeSetting: UNNotificationSetting {
        .notSupported
    }

    public var soundSetting: UNNotificationSetting {
        .notSupported
    }

    public var criticalAlertSetting: UNNotificationSetting {
        .notSupported
    }

    public var announcementSetting: UNNotificationSetting {
        .notSupported
    }

    public var scheduledDeliverySetting: UNNotificationSetting {
        .notSupported
    }

    public var timeSensitiveSetting: UNNotificationSetting {
        .notSupported
    }

    public var alertStyle: UNAlertStyle {
        .none
    }

    public var showPreviewsSetting: UNShowPreviewsSetting {
        .always
    }

    public var providesAppNotificationSettings: Bool {
        false
    }

    public var directMessagesSetting: UNNotificationSetting {
        .notSupported
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("UNNotificationSettings.init(coder:)")
    }

    public func encode(with coder: NSCoder) {
        nashiUnimplemented("UNNotificationSettings.encode(with:)")
    }

    public class var supportsSecureCoding: Bool {
        nashiUnimplemented("UNNotificationSettings.supportsSecureCoding")
    }

    public func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("UNNotificationSettings.copy(with:)")
    }
}

private final class FreshNotificationSettings: UNNotificationSettings {
    override func isEqual(_ object: Any?) -> Bool {
        object is FreshNotificationSettings
    }

    override var hash: Int { authorizationStatus.hashValue }
}

@frozen public struct UNNotificationSetting: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int
    public init?(rawValue: Int) { self.rawValue = rawValue }

    public static let notSupported = Self(rawValue: 0)!
    public static let disabled = Self(rawValue: 1)!
    public static let enabled = Self(rawValue: 2)!
}

@frozen public struct UNAlertStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int
    public init?(rawValue: Int) { self.rawValue = rawValue }

    public static let none = Self(rawValue: 0)!
    public static let banner = Self(rawValue: 1)!
    public static let alert = Self(rawValue: 2)!
}

@frozen public struct UNShowPreviewsSetting: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int
    public init?(rawValue: Int) { self.rawValue = rawValue }

    public static let always = Self(rawValue: 0)!
    public static let whenAuthenticated = Self(rawValue: 1)!
    public static let never = Self(rawValue: 2)!
}

@frozen public struct UNAuthorizationStatus: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: Int
    public init?(rawValue: Int) { self.rawValue = rawValue }

    public static let notDetermined = Self(rawValue: 0)!
    public static let denied = Self(rawValue: 1)!
    public static let authorized = Self(rawValue: 2)!
    public static let provisional = Self(rawValue: 3)!
    public static let ephemeral = Self(rawValue: 4)!
}

@frozen public struct UNAuthorizationOptions: OptionSet, Sendable, BitwiseCopyable {
    private let storage: UInt

    public init(rawValue: UInt) { storage = rawValue }
    public var rawValue: UInt { storage }

    public static var sound: UNAuthorizationOptions { Self(rawValue: 1 << 1) }
    public static var alert: UNAuthorizationOptions { Self(rawValue: 1 << 2) }
    public static var badge: UNAuthorizationOptions { Self(rawValue: 1 << 0) }
    public static var carPlay: UNAuthorizationOptions { Self(rawValue: 1 << 3) }
    public static var criticalAlert: UNAuthorizationOptions { Self(rawValue: 1 << 4) }
    public static var providesAppNotificationSettings: UNAuthorizationOptions { Self(rawValue: 1 << 5) }
    public static var provisional: UNAuthorizationOptions { Self(rawValue: 1 << 6) }
    @available(*, deprecated)
    public static var announcement: UNAuthorizationOptions { Self(rawValue: 1 << 7) }
    @available(*, deprecated)
    public static var timeSensitive: UNAuthorizationOptions { Self(rawValue: 1 << 8) }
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

@objc(UNNotificationCategory)
public class UNNotificationCategory: NSObject {
    private init(unavailable: Void) { nashiUnimplemented("UNNotificationCategory.init") }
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
