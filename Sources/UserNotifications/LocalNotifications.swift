// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/UserNotifications/LocalNotifications.md.
public import Foundation
internal import NashiRuntime

@objc(UNNotificationContent)
public class UNNotificationContent: NSObject, NSCopying, NSMutableCopying, NSSecureCoding {
    public override init() {
        nashiUnimplemented("UNNotificationContent.init()")
    }

    public var title: String { nashiUnimplemented("UNNotificationContent.title") }
    public var subtitle: String { nashiUnimplemented("UNNotificationContent.subtitle") }
    public var body: String { nashiUnimplemented("UNNotificationContent.body") }
    public var badge: NSNumber? { nashiUnimplemented("UNNotificationContent.badge") }
    public var sound: UNNotificationSound? { nashiUnimplemented("UNNotificationContent.sound") }
    public var userInfo: [AnyHashable: Any] { nashiUnimplemented("UNNotificationContent.userInfo") }
    public var categoryIdentifier: String { nashiUnimplemented("UNNotificationContent.categoryIdentifier") }
    public var threadIdentifier: String { nashiUnimplemented("UNNotificationContent.threadIdentifier") }
    public var launchImageName: String { nashiUnimplemented("UNNotificationContent.launchImageName") }
    public var targetContentIdentifier: String? { nashiUnimplemented("UNNotificationContent.targetContentIdentifier") }
    public var relevanceScore: Double { nashiUnimplemented("UNNotificationContent.relevanceScore") }
    public var filterCriteria: String? { nashiUnimplemented("UNNotificationContent.filterCriteria") }
    @available(*, deprecated)
    public var summaryArgument: String { nashiUnimplemented("UNNotificationContent.summaryArgument") }
    @available(*, deprecated)
    public var summaryArgumentCount: Int { nashiUnimplemented("UNNotificationContent.summaryArgumentCount") }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("UNNotificationContent.init(coder:)")
    }

    public func encode(with coder: NSCoder) {
        nashiUnimplemented("UNNotificationContent.encode(with:)")
    }

    public class var supportsSecureCoding: Bool {
        nashiUnimplemented("UNNotificationContent.supportsSecureCoding")
    }

    public func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("UNNotificationContent.copy(with:)")
    }

    public func mutableCopy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("UNNotificationContent.mutableCopy(with:)")
    }
}

@objc(UNMutableNotificationContent)
public class UNMutableNotificationContent: UNNotificationContent {
    public override init() {
        nashiUnimplemented("UNMutableNotificationContent.init()")
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("UNMutableNotificationContent.init(coder:)")
    }

    public override var title: String {
        get { nashiUnimplemented("UNMutableNotificationContent.title") }
        set { nashiUnimplemented("UNMutableNotificationContent.title") }
    }
    public override var subtitle: String {
        get { nashiUnimplemented("UNMutableNotificationContent.subtitle") }
        set { nashiUnimplemented("UNMutableNotificationContent.subtitle") }
    }
    public override var body: String {
        get { nashiUnimplemented("UNMutableNotificationContent.body") }
        set { nashiUnimplemented("UNMutableNotificationContent.body") }
    }
    public override var badge: NSNumber? {
        get { nashiUnimplemented("UNMutableNotificationContent.badge") }
        set { nashiUnimplemented("UNMutableNotificationContent.badge") }
    }
    public override var sound: UNNotificationSound? {
        get { nashiUnimplemented("UNMutableNotificationContent.sound") }
        set { nashiUnimplemented("UNMutableNotificationContent.sound") }
    }
    public override var userInfo: [AnyHashable: Any] {
        get { nashiUnimplemented("UNMutableNotificationContent.userInfo") }
        set { nashiUnimplemented("UNMutableNotificationContent.userInfo") }
    }
    public override var categoryIdentifier: String {
        get { nashiUnimplemented("UNMutableNotificationContent.categoryIdentifier") }
        set { nashiUnimplemented("UNMutableNotificationContent.categoryIdentifier") }
    }
    public override var threadIdentifier: String {
        get { nashiUnimplemented("UNMutableNotificationContent.threadIdentifier") }
        set { nashiUnimplemented("UNMutableNotificationContent.threadIdentifier") }
    }
    public override var launchImageName: String {
        get { nashiUnimplemented("UNMutableNotificationContent.launchImageName") }
        set { nashiUnimplemented("UNMutableNotificationContent.launchImageName") }
    }
    public override var targetContentIdentifier: String? {
        get { nashiUnimplemented("UNMutableNotificationContent.targetContentIdentifier") }
        set { nashiUnimplemented("UNMutableNotificationContent.targetContentIdentifier") }
    }
    public override var relevanceScore: Double {
        get { nashiUnimplemented("UNMutableNotificationContent.relevanceScore") }
        set { nashiUnimplemented("UNMutableNotificationContent.relevanceScore") }
    }
    public override var filterCriteria: String? {
        get { nashiUnimplemented("UNMutableNotificationContent.filterCriteria") }
        set { nashiUnimplemented("UNMutableNotificationContent.filterCriteria") }
    }
    @available(*, deprecated)
    public override var summaryArgument: String {
        get { nashiUnimplemented("UNMutableNotificationContent.summaryArgument") }
        set { nashiUnimplemented("UNMutableNotificationContent.summaryArgument") }
    }
    @available(*, deprecated)
    public override var summaryArgumentCount: Int {
        get { nashiUnimplemented("UNMutableNotificationContent.summaryArgumentCount") }
        set { nashiUnimplemented("UNMutableNotificationContent.summaryArgumentCount") }
    }
}

@objc(UNNotificationRequest)
public class UNNotificationRequest: NSObject, NSCopying, NSSecureCoding {
    private init(unavailable: Void) { nashiUnimplemented("UNNotificationRequest.init") }

    public convenience init(identifier: String, content: UNNotificationContent, trigger: UNNotificationTrigger?) {
        nashiUnimplemented("UNNotificationRequest.init(identifier:content:trigger:)")
    }

    public var identifier: String { nashiUnimplemented("UNNotificationRequest.identifier") }
    public var content: UNNotificationContent { nashiUnimplemented("UNNotificationRequest.content") }
    public var trigger: UNNotificationTrigger? { nashiUnimplemented("UNNotificationRequest.trigger") }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("UNNotificationRequest.init(coder:)")
    }

    public func encode(with coder: NSCoder) {
        nashiUnimplemented("UNNotificationRequest.encode(with:)")
    }

    public class var supportsSecureCoding: Bool {
        nashiUnimplemented("UNNotificationRequest.supportsSecureCoding")
    }

    public func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("UNNotificationRequest.copy(with:)")
    }
}

@objc(UNNotificationTrigger)
public class UNNotificationTrigger: NSObject, NSCopying, NSSecureCoding {
    private init(unavailable: Void) { nashiUnimplemented("UNNotificationTrigger.init") }

    public var repeats: Bool { nashiUnimplemented("UNNotificationTrigger.repeats") }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("UNNotificationTrigger.init(coder:)")
    }

    public func encode(with coder: NSCoder) {
        nashiUnimplemented("UNNotificationTrigger.encode(with:)")
    }

    public class var supportsSecureCoding: Bool {
        nashiUnimplemented("UNNotificationTrigger.supportsSecureCoding")
    }

    public func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("UNNotificationTrigger.copy(with:)")
    }
}

@objc(UNTimeIntervalNotificationTrigger)
public class UNTimeIntervalNotificationTrigger: UNNotificationTrigger {
    public convenience init(timeInterval: TimeInterval, repeats: Bool) {
        nashiUnimplemented("UNTimeIntervalNotificationTrigger.init(timeInterval:repeats:)")
    }

    public var timeInterval: TimeInterval { nashiUnimplemented("UNTimeIntervalNotificationTrigger.timeInterval") }

    public func nextTriggerDate() -> Date? {
        nashiUnimplemented("UNTimeIntervalNotificationTrigger.nextTriggerDate()")
    }
}

@objc(UNCalendarNotificationTrigger)
public class UNCalendarNotificationTrigger: UNNotificationTrigger {
    public convenience init(dateMatching dateComponents: DateComponents, repeats: Bool) {
        nashiUnimplemented("UNCalendarNotificationTrigger.init(dateMatching:repeats:)")
    }

    public var dateComponents: DateComponents { nashiUnimplemented("UNCalendarNotificationTrigger.dateComponents") }

    public func nextTriggerDate() -> Date? {
        nashiUnimplemented("UNCalendarNotificationTrigger.nextTriggerDate()")
    }
}

public struct UNNotificationSoundName: RawRepresentable, Hashable, Sendable {
    public init(_ rawValue: String) { nashiUnimplemented("UNNotificationSoundName.init(_:)") }
    public init(rawValue: String) { nashiUnimplemented("UNNotificationSoundName.init(rawValue:)") }
    public var rawValue: String { nashiUnimplemented("UNNotificationSoundName.rawValue") }
}

@objc(UNNotificationSound)
public class UNNotificationSound: NSObject, NSCopying, NSSecureCoding {
    private init(unavailable: Void) { nashiUnimplemented("UNNotificationSound.init") }

    public convenience init(named name: UNNotificationSoundName) {
        nashiUnimplemented("UNNotificationSound.init(named:)")
    }

    public class var `default`: UNNotificationSound {
        nashiUnimplemented("UNNotificationSound.default")
    }

    public class var defaultCritical: UNNotificationSound {
        nashiUnimplemented("UNNotificationSound.defaultCritical")
    }

    public class func defaultCriticalSound(withAudioVolume volume: Float) -> Self {
        nashiUnimplemented("UNNotificationSound.defaultCriticalSound(withAudioVolume:)")
    }

    public class func criticalSoundNamed(_ name: UNNotificationSoundName) -> Self {
        nashiUnimplemented("UNNotificationSound.criticalSoundNamed(_:)")
    }

    public class func criticalSoundNamed(_ name: UNNotificationSoundName, withAudioVolume volume: Float) -> Self {
        nashiUnimplemented("UNNotificationSound.criticalSoundNamed(_:withAudioVolume:)")
    }

    public class var defaultRingtone: UNNotificationSound {
        nashiUnimplemented("UNNotificationSound.defaultRingtone")
    }

    public class func ringtoneSoundNamed(_ name: UNNotificationSoundName) -> Self {
        nashiUnimplemented("UNNotificationSound.ringtoneSoundNamed(_:)")
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("UNNotificationSound.init(coder:)")
    }

    public func encode(with coder: NSCoder) {
        nashiUnimplemented("UNNotificationSound.encode(with:)")
    }

    public class var supportsSecureCoding: Bool {
        nashiUnimplemented("UNNotificationSound.supportsSecureCoding")
    }

    public func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("UNNotificationSound.copy(with:)")
    }
}

@objc(UNNotification)
public class UNNotification: NSObject, NSCopying, NSSecureCoding {
    private init(unavailable: Void) { nashiUnimplemented("UNNotification.init") }

    public var date: Date { nashiUnimplemented("UNNotification.date") }
    public var request: UNNotificationRequest { nashiUnimplemented("UNNotification.request") }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("UNNotification.init(coder:)")
    }

    public func encode(with coder: NSCoder) {
        nashiUnimplemented("UNNotification.encode(with:)")
    }

    public class var supportsSecureCoding: Bool {
        nashiUnimplemented("UNNotification.supportsSecureCoding")
    }

    public func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("UNNotification.copy(with:)")
    }
}

@objc(UNNotificationResponse)
public class UNNotificationResponse: NSObject, NSCopying, NSSecureCoding {
    private init(unavailable: Void) { nashiUnimplemented("UNNotificationResponse.init") }

    public var actionIdentifier: String { nashiUnimplemented("UNNotificationResponse.actionIdentifier") }
    public var notification: UNNotification { nashiUnimplemented("UNNotificationResponse.notification") }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("UNNotificationResponse.init(coder:)")
    }

    public func encode(with coder: NSCoder) {
        nashiUnimplemented("UNNotificationResponse.encode(with:)")
    }

    public class var supportsSecureCoding: Bool {
        nashiUnimplemented("UNNotificationResponse.supportsSecureCoding")
    }

    public func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("UNNotificationResponse.copy(with:)")
    }
}

public var UNNotificationDefaultActionIdentifier: String { nashiUnimplemented("UNNotificationDefaultActionIdentifier") }

public var UNNotificationDismissActionIdentifier: String { nashiUnimplemented("UNNotificationDismissActionIdentifier") }

@frozen public struct UNNotificationPresentationOptions: OptionSet, Sendable, BitwiseCopyable {
    private let storage: UInt

    public init(rawValue: UInt) { nashiUnimplemented("UNNotificationPresentationOptions.init(rawValue:)") }
    public var rawValue: UInt { nashiUnimplemented("UNNotificationPresentationOptions.rawValue") }

    public static var badge: UNNotificationPresentationOptions { nashiUnimplemented("UNNotificationPresentationOptions.badge") }
    @available(*, deprecated)
    public static var alert: UNNotificationPresentationOptions { nashiUnimplemented("UNNotificationPresentationOptions.alert") }
    public static var banner: UNNotificationPresentationOptions { nashiUnimplemented("UNNotificationPresentationOptions.banner") }
    public static var list: UNNotificationPresentationOptions { nashiUnimplemented("UNNotificationPresentationOptions.list") }
    public static var sound: UNNotificationPresentationOptions { nashiUnimplemented("UNNotificationPresentationOptions.sound") }
}

// Swift-defined option sets need a bridge to participate in an Objective-C optional
// requirement.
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
