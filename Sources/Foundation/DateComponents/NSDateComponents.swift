// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsdatecomponents and the pages of its
// members (docs/spec/Foundation/DateComponents.md, "Declarations"). Every body is a trap.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSDateComponents)
open class NSDateComponents: NSObject, NSCopying, NSSecureCoding {
    public override init() {
        nashiUnimplemented("NSDateComponents.init()")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSDateComponents.init(coder:)")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("NSDateComponents.encode(with:)")
    }

    open class var supportsSecureCoding: Bool {
        nashiUnimplemented("NSDateComponents.supportsSecureCoding")
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSDateComponents.copy(with:)")
    }

    open override func isEqual(_ object: Any?) -> Bool {
        nashiUnimplemented("NSDateComponents.isEqual(_:)")
    }

    open override var hash: Int {
        nashiUnimplemented("NSDateComponents.hash")
    }

    open var calendar: Calendar? {
        get { nashiUnimplemented("NSDateComponents.calendar") }
        set { nashiUnimplemented("NSDateComponents.calendar") }
    }

    open var timeZone: TimeZone? {
        get { nashiUnimplemented("NSDateComponents.timeZone") }
        set { nashiUnimplemented("NSDateComponents.timeZone") }
    }

    open var era: Int {
        get { nashiUnimplemented("NSDateComponents.era") }
        set { nashiUnimplemented("NSDateComponents.era") }
    }

    open var year: Int {
        get { nashiUnimplemented("NSDateComponents.year") }
        set { nashiUnimplemented("NSDateComponents.year") }
    }

    open var month: Int {
        get { nashiUnimplemented("NSDateComponents.month") }
        set { nashiUnimplemented("NSDateComponents.month") }
    }

    open var day: Int {
        get { nashiUnimplemented("NSDateComponents.day") }
        set { nashiUnimplemented("NSDateComponents.day") }
    }

    open var hour: Int {
        get { nashiUnimplemented("NSDateComponents.hour") }
        set { nashiUnimplemented("NSDateComponents.hour") }
    }

    open var minute: Int {
        get { nashiUnimplemented("NSDateComponents.minute") }
        set { nashiUnimplemented("NSDateComponents.minute") }
    }

    open var second: Int {
        get { nashiUnimplemented("NSDateComponents.second") }
        set { nashiUnimplemented("NSDateComponents.second") }
    }

    open var nanosecond: Int {
        get { nashiUnimplemented("NSDateComponents.nanosecond") }
        set { nashiUnimplemented("NSDateComponents.nanosecond") }
    }

    open var weekday: Int {
        get { nashiUnimplemented("NSDateComponents.weekday") }
        set { nashiUnimplemented("NSDateComponents.weekday") }
    }

    open var weekdayOrdinal: Int {
        get { nashiUnimplemented("NSDateComponents.weekdayOrdinal") }
        set { nashiUnimplemented("NSDateComponents.weekdayOrdinal") }
    }

    open var quarter: Int {
        get { nashiUnimplemented("NSDateComponents.quarter") }
        set { nashiUnimplemented("NSDateComponents.quarter") }
    }

    open var weekOfMonth: Int {
        get { nashiUnimplemented("NSDateComponents.weekOfMonth") }
        set { nashiUnimplemented("NSDateComponents.weekOfMonth") }
    }

    open var weekOfYear: Int {
        get { nashiUnimplemented("NSDateComponents.weekOfYear") }
        set { nashiUnimplemented("NSDateComponents.weekOfYear") }
    }

    open var yearForWeekOfYear: Int {
        get { nashiUnimplemented("NSDateComponents.yearForWeekOfYear") }
        set { nashiUnimplemented("NSDateComponents.yearForWeekOfYear") }
    }

    @available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
    open var dayOfYear: Int {
        get { nashiUnimplemented("NSDateComponents.dayOfYear") }
        set { nashiUnimplemented("NSDateComponents.dayOfYear") }
    }

    open var isLeapMonth: Bool {
        get { nashiUnimplemented("NSDateComponents.isLeapMonth") }
        set { nashiUnimplemented("NSDateComponents.isLeapMonth") }
    }

    @available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
    open var isRepeatedDay: Bool {
        get { nashiUnimplemented("NSDateComponents.isRepeatedDay") }
        set { nashiUnimplemented("NSDateComponents.isRepeatedDay") }
    }

    open var date: Date? {
        nashiUnimplemented("NSDateComponents.date")
    }

    open var isValidDate: Bool {
        nashiUnimplemented("NSDateComponents.isValidDate")
    }

    open func isValidDate(in calendar: Calendar) -> Bool {
        nashiUnimplemented("NSDateComponents.isValidDate(in:)")
    }

    open func value(forComponent unit: NSCalendar.Unit) -> Int {
        nashiUnimplemented("NSDateComponents.value(forComponent:)")
    }

    open func setValue(_ value: Int, forComponent unit: NSCalendar.Unit) {
        nashiUnimplemented("NSDateComponents.setValue(_:forComponent:)")
    }

    @available(iOS, introduced: 2.0, deprecated: 7.0)
    open func week() -> Int {
        nashiUnimplemented("NSDateComponents.week()")
    }

    @available(iOS, introduced: 2.0, deprecated: 7.0)
    open func setWeek(_ v: Int) {
        nashiUnimplemented("NSDateComponents.setWeek(_:)")
    }
}

// https://developer.apple.com/documentation/foundation/nsdatecomponentundefined
public var NSDateComponentUndefined: Int {
    nashiUnimplemented("NSDateComponentUndefined")
}

// https://developer.apple.com/documentation/foundation/nsundefineddatecomponent
@available(iOS, introduced: 2.0, deprecated: 8.0)
@available(macOS, introduced: 10.4, deprecated: 10.10)
public var NSUndefinedDateComponent: Int {
    nashiUnimplemented("NSUndefinedDateComponent")
}
