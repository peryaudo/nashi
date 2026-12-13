// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsdate, the pages of its members and
// https://developer.apple.com/documentation/foundation/nstimeintervalsince1970, answering as
// docs/spec/Foundation/ValueClasses.md records (below "memo"). The selectors are those of the
// Objective-C side of the same pages; `compare(_:)` has none, since ComparisonResult is a Swift
// type here. `description` is added in DateSupport.m, and `customPlaygroundQuickLook` in
// ThirdParty/swift-overlay/Sources/Foundation/NSDateQuickLook.swift. Every member reads the instant
// through `timeIntervalSinceReferenceDate`, the primitive a subclass overrides (memo, D45, T13). A
// date cannot change, and its copy is the receiver itself (docs/spec/Foundation/Date.md, A19).

import ObjectiveC
import FoundationEssentials
import FoundationInternationalization
internal import NashiRuntime

/// The seconds from the first instant of 1970 to that of 2001, in UTC.
public let NSTimeIntervalSince1970: Double = 978_307_200

@objc(NSDate)
open class NSDate: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    private let interval: TimeInterval

    /// The current instant.
    public override init() {
        interval = Date().timeIntervalSinceReferenceDate
        super.init()
    }

    /// Only NSDate itself is made here: a subclass overrides this initializer and ends in
    /// `init()` (memo, T13 under "Ended the process").
    @objc(initWithTimeIntervalSinceReferenceDate:)
    public init(timeIntervalSinceReferenceDate ti: TimeInterval) {
        interval = ti
        super.init()
        guard type(of: self) == NSDate.self else {
            fatalError("NSDate.init(timeIntervalSinceReferenceDate:): a subclass must override it and end in init()")
        }
    }

    @objc(initWithTimeIntervalSince1970:)
    public convenience init(timeIntervalSince1970 secs: TimeInterval) {
        self.init(timeIntervalSinceReferenceDate: secs - NSTimeIntervalSince1970)
    }

    @objc(initWithTimeIntervalSinceNow:)
    public convenience init(timeIntervalSinceNow secs: TimeInterval) {
        self.init(timeIntervalSinceReferenceDate: secs + NSDate.timeIntervalSinceReferenceDate)
    }

    @objc(initWithTimeInterval:sinceDate:)
    public convenience init(timeInterval secsToBeAdded: TimeInterval, since date: Date) {
        self.init(timeIntervalSinceReferenceDate: date.timeIntervalSinceReferenceDate + secsToBeAdded)
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        // NSCoding.md Y14. The interval is a real, including nonfinite values.
        if coder.allowsKeyedCoding {
            interval = coder.decodeDouble(forKey: "NS.time")
        } else {
            var seconds = 0.0
            coder.decodeValue(ofObjCType: "d", at: &seconds, size: MemoryLayout<Double>.size)
            interval = seconds
        }
        guard coder.error == nil else { return nil }
        super.init()
    }

    @objc(encodeWithCoder:)
    open func encode(with coder: NSCoder) {
        var seconds = timeIntervalSinceReferenceDate
        if coder.allowsKeyedCoding {
            coder.encode(seconds, forKey: "NS.time")
        } else {
            coder.encodeValue(ofObjCType: "d", at: &seconds)
        }
    }

    /// True (docs/spec/Foundation/ValueClasses.md, R1).
    @objc
    open class var supportsSecureCoding: Bool {
        true
    }

    // The instant

    @objc
    open var timeIntervalSinceReferenceDate: TimeInterval {
        interval
    }

    @objc
    open class var timeIntervalSinceReferenceDate: TimeInterval {
        Date().timeIntervalSinceReferenceDate
    }

    @objc
    open var timeIntervalSince1970: TimeInterval {
        timeIntervalSinceReferenceDate + NSTimeIntervalSince1970
    }

    @objc
    open var timeIntervalSinceNow: TimeInterval {
        timeIntervalSinceReferenceDate - NSDate.timeIntervalSinceReferenceDate
    }

    @objc(timeIntervalSinceDate:)
    open func timeIntervalSince(_ anotherDate: Date) -> TimeInterval {
        timeIntervalSinceReferenceDate - anotherDate.timeIntervalSinceReferenceDate
    }

    /// A date of the receiver's class (memo, T13).
    @objc(dateByAddingTimeInterval:)
    open func addingTimeInterval(_ ti: TimeInterval) -> Self {
        unsafeDowncast(dateOfClass(self, timeIntervalSinceReferenceDate + ti), to: Self.self)
    }

    @objc
    open class var distantFuture: Date {
        Date.distantFuture
    }

    @objc
    open class var distantPast: Date {
        Date.distantPast
    }

    @objc
    open class var now: Date {
        Date()
    }

    // Comparing

    /// An interval that is not a number is neither before nor after another (memo, T6).
    open func compare(_ other: Date) -> ComparisonResult {
        let own = timeIntervalSinceReferenceDate, given = other.timeIntervalSinceReferenceDate
        return own < given ? .orderedAscending : own > given ? .orderedDescending : .orderedSame
    }

    /// Two dates that are not a number are equal (memo, T7).
    @objc(isEqualToDate:)
    open func isEqual(to otherDate: Date) -> Bool {
        let own = timeIntervalSinceReferenceDate, given = otherDate.timeIntervalSinceReferenceDate
        return own == given || (own.isNaN && given.isNaN)
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSDate else {
            return false
        }
        return isEqual(to: Date(timeIntervalSinceReferenceDate: other.timeIntervalSinceReferenceDate))
    }

    /// Except at 0, the hash is not the interval's truncation, floor or bit pattern (memo, H5);
    /// the hash of the interval as an `NSNumber` is Nashi's choice among what is left (memo, N21).
    open override var hash: Int {
        NSNumber(value: timeIntervalSinceReferenceDate).hash
    }

    @objc(earlierDate:)
    open func earlierDate(_ anotherDate: Date) -> Date {
        timeIntervalSince(anotherDate) > 0 ? anotherDate : value
    }

    @objc(laterDate:)
    open func laterDate(_ anotherDate: Date) -> Date {
        timeIntervalSince(anotherDate) < 0 ? anotherDate : value
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    // Describing

    /// The page names an NSLocale or nil. Any other object, the dictionary of older programs among
    /// them, is not implemented.
    @objc(descriptionWithLocale:)
    open func description(with locale: Any?) -> String {
        switch locale {
        case nil: value.description
        case let locale as Locale: value.description(with: locale)
        case let locale as NSLocale: value.description(with: locale.locale)
        default: nashiUnimplemented("NSDate.description(with:)")
        }
    }

    /// The value it bridges to.
    internal var value: Date {
        Date(timeIntervalSinceReferenceDate: timeIntervalSinceReferenceDate)
    }
}

/// `[[[date class] alloc] initWithTimeIntervalSinceReferenceDate:interval]` (DateSupport.m).
@_silgen_name("_NashiDateOfClass")
private func dateOfClass(_ date: NSDate, _ interval: TimeInterval) -> NSDate

@_cdecl("_NashiDateDescription")
internal func dateDescription(_ date: NSDate) -> NSString {
    date.value.description._bridgeToObjectiveC()
}
