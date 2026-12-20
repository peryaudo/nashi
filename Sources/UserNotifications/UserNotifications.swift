// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/UserNotifications/FirstAppInventory.md and docs/spec/UserNotifications/Center.md.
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

    public func requestAuthorization(options: UNAuthorizationOptions = [], completionHandler: @escaping @Sendable (Bool, (any Error)?) -> Void) {
        nashiUnimplemented("UNUserNotificationCenter.requestAuthorization(options:completionHandler:)")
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

    @objc(userNotificationCenter:openSettingsForNotification:)
    optional func userNotificationCenter(_ center: UNUserNotificationCenter, openSettingsFor notification: UNNotification?)
}

@objc(UNNotificationSettings)
public class UNNotificationSettings: NSObject, NSCopying, NSSecureCoding {
    private init(unavailable: Void) { nashiUnimplemented("UNNotificationSettings.init") }

    public var authorizationStatus: UNAuthorizationStatus {
        nashiUnimplemented("UNNotificationSettings.authorizationStatus")
    }

    public var notificationCenterSetting: UNNotificationSetting {
        nashiUnimplemented("UNNotificationSettings.notificationCenterSetting")
    }

    public var lockScreenSetting: UNNotificationSetting {
        nashiUnimplemented("UNNotificationSettings.lockScreenSetting")
    }

    public var carPlaySetting: UNNotificationSetting {
        nashiUnimplemented("UNNotificationSettings.carPlaySetting")
    }

    public var alertSetting: UNNotificationSetting {
        nashiUnimplemented("UNNotificationSettings.alertSetting")
    }

    public var badgeSetting: UNNotificationSetting {
        nashiUnimplemented("UNNotificationSettings.badgeSetting")
    }

    public var soundSetting: UNNotificationSetting {
        nashiUnimplemented("UNNotificationSettings.soundSetting")
    }

    public var criticalAlertSetting: UNNotificationSetting {
        nashiUnimplemented("UNNotificationSettings.criticalAlertSetting")
    }

    public var announcementSetting: UNNotificationSetting {
        nashiUnimplemented("UNNotificationSettings.announcementSetting")
    }

    public var scheduledDeliverySetting: UNNotificationSetting {
        nashiUnimplemented("UNNotificationSettings.scheduledDeliverySetting")
    }

    public var timeSensitiveSetting: UNNotificationSetting {
        nashiUnimplemented("UNNotificationSettings.timeSensitiveSetting")
    }

    public var alertStyle: UNAlertStyle {
        nashiUnimplemented("UNNotificationSettings.alertStyle")
    }

    public var showPreviewsSetting: UNShowPreviewsSetting {
        nashiUnimplemented("UNNotificationSettings.showPreviewsSetting")
    }

    public var providesAppNotificationSettings: Bool {
        nashiUnimplemented("UNNotificationSettings.providesAppNotificationSettings")
    }

    public var directMessagesSetting: UNNotificationSetting {
        nashiUnimplemented("UNNotificationSettings.directMessagesSetting")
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

public enum UNNotificationSetting: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case notSupported
    case disabled
    case enabled

    public init?(rawValue: Int) { nashiUnimplemented("UNNotificationSetting.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UNNotificationSetting.rawValue") }
}

public enum UNAlertStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case none
    case banner
    case alert

    public init?(rawValue: Int) { nashiUnimplemented("UNAlertStyle.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UNAlertStyle.rawValue") }
}

public enum UNShowPreviewsSetting: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    case always
    case whenAuthenticated
    case never

    public init?(rawValue: Int) { nashiUnimplemented("UNShowPreviewsSetting.init(rawValue:)") }
    public var rawValue: Int { nashiUnimplemented("UNShowPreviewsSetting.rawValue") }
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
    public static var badge: UNAuthorizationOptions { nashiUnimplemented("UNAuthorizationOptions.badge") }
    public static var carPlay: UNAuthorizationOptions { nashiUnimplemented("UNAuthorizationOptions.carPlay") }
    public static var criticalAlert: UNAuthorizationOptions { nashiUnimplemented("UNAuthorizationOptions.criticalAlert") }
    public static var providesAppNotificationSettings: UNAuthorizationOptions { nashiUnimplemented("UNAuthorizationOptions.providesAppNotificationSettings") }
    public static var provisional: UNAuthorizationOptions { nashiUnimplemented("UNAuthorizationOptions.provisional") }
    @available(*, deprecated)
    public static var announcement: UNAuthorizationOptions { nashiUnimplemented("UNAuthorizationOptions.announcement") }
    @available(*, deprecated)
    public static var timeSensitive: UNAuthorizationOptions { nashiUnimplemented("UNAuthorizationOptions.timeSensitive") }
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
