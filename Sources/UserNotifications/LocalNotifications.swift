// SPDX-License-Identifier: Apache-2.0

// The types of docs/spec/UserNotifications/LocalNotifications.md.
public import Foundation
internal import NashiRuntime

@objc(UNNotificationContent)
public class UNNotificationContent: NSObject, NSCopying, NSMutableCopying, NSSecureCoding {
    fileprivate struct Fields {
        var title = ""
        var subtitle = ""
        var body = ""
        var badge: NSNumber?
        var sound: UNNotificationSound?
        var userInfo: [AnyHashable: Any] = [:]
        var launchImageName = ""
        var targetContentIdentifier: String?
        var relevanceScore = 0.0
    }

    fileprivate var fields = Fields()

    public override init() {
        super.init()
    }

    public var title: String { fields.title }
    public var subtitle: String { fields.subtitle }
    public var body: String { fields.body }
    public var badge: NSNumber? { fields.badge }
    public var sound: UNNotificationSound? { fields.sound }
    public var userInfo: [AnyHashable: Any] { fields.userInfo }
    public var categoryIdentifier: String { nashiUnimplemented("UNNotificationContent.categoryIdentifier") }
    public var threadIdentifier: String { nashiUnimplemented("UNNotificationContent.threadIdentifier") }
    public var launchImageName: String { fields.launchImageName }
    public var targetContentIdentifier: String? { fields.targetContentIdentifier }
    public var relevanceScore: Double { fields.relevanceScore }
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
        let copy = UNNotificationContent()
        copy.fields = fields
        return copy
    }

    public func mutableCopy(with zone: NSZone? = nil) -> Any {
        let copy = UNMutableNotificationContent()
        copy.fields = fields
        return copy
    }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UNNotificationContent else { return false }
        let (a, b) = (fields, other.fields)
        return a.title == b.title && a.subtitle == b.subtitle && a.body == b.body && a.badge == b.badge
            && a.sound == b.sound && NSDictionary(dictionary: a.userInfo).isEqual(to: b.userInfo)
            && a.launchImageName == b.launchImageName && a.targetContentIdentifier == b.targetContentIdentifier
            && a.relevanceScore == b.relevanceScore
    }

    public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(fields.title)
        hasher.combine(fields.subtitle)
        hasher.combine(fields.body)
        return hasher.finalize()
    }
}

@objc(UNMutableNotificationContent)
public class UNMutableNotificationContent: UNNotificationContent {
    public override init() {
        super.init()
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("UNMutableNotificationContent.init(coder:)")
    }

    public override var title: String {
        get { fields.title }
        set { fields.title = newValue }
    }
    public override var subtitle: String {
        get { fields.subtitle }
        set { fields.subtitle = newValue }
    }
    public override var body: String {
        get { fields.body }
        set { fields.body = newValue }
    }
    public override var badge: NSNumber? {
        get { fields.badge }
        set { fields.badge = newValue }
    }
    public override var sound: UNNotificationSound? {
        get { fields.sound }
        set { fields.sound = newValue }
    }
    public override var userInfo: [AnyHashable: Any] {
        get { fields.userInfo }
        set { fields.userInfo = newValue }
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
        get { fields.launchImageName }
        set { fields.launchImageName = newValue }
    }
    public override var targetContentIdentifier: String? {
        get { fields.targetContentIdentifier }
        set { fields.targetContentIdentifier = newValue }
    }
    public override var relevanceScore: Double {
        get { fields.relevanceScore }
        set { fields.relevanceScore = newValue }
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
    private let storedIdentifier: String
    private let storedContent: UNNotificationContent
    private let storedTrigger: UNNotificationTrigger?

    private init(identifier: String, held: UNNotificationContent, trigger: UNNotificationTrigger?) {
        (storedIdentifier, storedContent, storedTrigger) = (identifier, held, trigger)
        super.init()
    }

    public convenience init(identifier: String, content: UNNotificationContent, trigger: UNNotificationTrigger?) {
        self.init(identifier: identifier, held: content.copy() as! UNNotificationContent, trigger: trigger)
    }

    public var identifier: String { storedIdentifier }
    public var content: UNNotificationContent { storedContent }
    public var trigger: UNNotificationTrigger? { storedTrigger }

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
        self
    }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UNNotificationRequest else { return false }
        return identifier == other.identifier && content.isEqual(other.content) && trigger == other.trigger
    }

    public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(identifier)
        hasher.combine(content.hash)
        return hasher.finalize()
    }
}

@objc(UNNotificationTrigger)
public class UNNotificationTrigger: NSObject, NSCopying, NSSecureCoding {
    private let isRepeating: Bool

    fileprivate init(repeating: Bool) {
        isRepeating = repeating
        super.init()
    }

    public var repeats: Bool { isRepeating }

    /// The first date after `date` at which the condition is met.
    func date(after date: Date) -> Date? {
        nashiUnimplemented("UNNotificationTrigger.date(after:)")
    }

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
        self
    }
}

@objc(UNTimeIntervalNotificationTrigger)
public class UNTimeIntervalNotificationTrigger: UNNotificationTrigger {
    private let interval: TimeInterval

    private init(interval: TimeInterval, repeating: Bool) {
        self.interval = interval
        super.init(repeating: repeating)
    }

    public convenience init(timeInterval: TimeInterval, repeats: Bool) {
        // The memo's "Ended the process"; NaN fails both comparisons.
        precondition(timeInterval > 0 && (!repeats || timeInterval >= 60),
                     "UNTimeIntervalNotificationTrigger.init(timeInterval:repeats:): the interval must be greater than 0, and at least 60 if repeating")
        self.init(interval: timeInterval, repeating: repeats)
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("UNTimeIntervalNotificationTrigger.init(coder:)")
    }

    public var timeInterval: TimeInterval { interval }

    public func nextTriggerDate() -> Date? {
        date(after: LocalNotificationService.shared.now())
    }

    override func date(after date: Date) -> Date? {
        date.addingTimeInterval(interval)
    }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UNTimeIntervalNotificationTrigger else { return false }
        return interval == other.interval && repeats == other.repeats
    }

    public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(interval)
        hasher.combine(repeats)
        return hasher.finalize()
    }
}

@objc(UNCalendarNotificationTrigger)
public class UNCalendarNotificationTrigger: UNNotificationTrigger {
    private let components: DateComponents

    private init(components: DateComponents, repeating: Bool) {
        self.components = components
        super.init(repeating: repeating)
    }

    public convenience init(dateMatching dateComponents: DateComponents, repeats: Bool) {
        self.init(components: dateComponents, repeating: repeats)
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("UNCalendarNotificationTrigger.init(coder:)")
    }

    public var dateComponents: DateComponents { components }

    public func nextTriggerDate() -> Date? {
        date(after: LocalNotificationService.shared.now())
    }

    override func date(after date: Date) -> Date? {
        var calendar = components.calendar ?? Calendar.current
        if let zone = components.timeZone { calendar.timeZone = zone }
        var matching = components
        matching.calendar = nil
        matching.timeZone = nil
        return calendar.nextDate(after: date, matching: matching, matchingPolicy: .nextTimePreservingSmallerComponents)
    }

    public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UNCalendarNotificationTrigger else { return false }
        return components == other.components && repeats == other.repeats
    }

    public override var hash: Int {
        var hasher = Hasher()
        hasher.combine(components)
        hasher.combine(repeats)
        return hasher.finalize()
    }
}

public struct UNNotificationSoundName: RawRepresentable, Hashable, Sendable {
    public let rawValue: String
    public init(_ rawValue: String) { self.rawValue = rawValue }
    public init(rawValue: String) { self.rawValue = rawValue }
}

@objc(UNNotificationSound)
public class UNNotificationSound: NSObject, NSCopying, NSSecureCoding {
    /// Nil for the default sound.
    private let name: UNNotificationSoundName?

    private init(name: UNNotificationSoundName?) {
        self.name = name
        super.init()
    }

    public convenience init(named name: UNNotificationSoundName) {
        self.init(name: name)
    }

    public class var `default`: UNNotificationSound {
        UNNotificationSound(name: nil)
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
        self
    }

    public override func isEqual(_ object: Any?) -> Bool {
        (object as? UNNotificationSound).map { $0.name == name } ?? false
    }

    public override var hash: Int { name?.hashValue ?? 0 }
}

@objc(UNNotification)
public class UNNotification: NSObject, NSCopying, NSSecureCoding {
    private let storedDate: Date
    private let storedRequest: UNNotificationRequest

    init(date: Date, request: UNNotificationRequest) {
        (storedDate, storedRequest) = (date, request)
        super.init()
    }

    public var date: Date { storedDate }
    public var request: UNNotificationRequest { storedRequest }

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
        self
    }
}

@objc(UNNotificationResponse)
public class UNNotificationResponse: NSObject, NSCopying, NSSecureCoding {
    private let storedAction: String
    private let storedNotification: UNNotification

    init(actionIdentifier: String, notification: UNNotification) {
        (storedAction, storedNotification) = (actionIdentifier, notification)
        super.init()
    }

    public var actionIdentifier: String { storedAction }
    public var notification: UNNotification { storedNotification }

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
        self
    }
}

public var UNNotificationDefaultActionIdentifier: String { "com.apple.UNNotificationDefaultActionIdentifier" }

public var UNNotificationDismissActionIdentifier: String { "com.apple.UNNotificationDismissActionIdentifier" }

@frozen public struct UNNotificationPresentationOptions: OptionSet, Sendable, BitwiseCopyable {
    private let storage: UInt

    public init(rawValue: UInt) { storage = rawValue }
    public var rawValue: UInt { storage }

    public static var badge: UNNotificationPresentationOptions { Self(rawValue: 1 << 0) }
    @available(*, deprecated)
    public static var alert: UNNotificationPresentationOptions { Self(rawValue: 1 << 2) }
    public static var banner: UNNotificationPresentationOptions { Self(rawValue: 1 << 4) }
    public static var list: UNNotificationPresentationOptions { Self(rawValue: 1 << 3) }
    public static var sound: UNNotificationPresentationOptions { Self(rawValue: 1 << 1) }
}

// Swift-defined option sets need a bridge to participate in an Objective-C optional
// requirement.
@_spi(Nashi) extension UNNotificationPresentationOptions: _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSNumber {
        NSNumber(value: rawValue)
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSNumber, result: inout Self?) {
        result = Self(rawValue: source.uintValue)
    }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSNumber, result: inout Self?) -> Bool {
        result = Self(rawValue: source.uintValue)
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSNumber?) -> Self {
        Self(rawValue: source?.uintValue ?? 0)
    }
}
