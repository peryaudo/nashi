// SPDX-License-Identifier: Apache-2.0
import ObjectiveC
import FoundationEssentials

@objc(NSDateComponents)
open class NSDateComponents: NSObject, NSCopying, NSSecureCoding {
    internal var components = DateComponents()

    // The NSCoding field names and flag representations are recorded in the spec memo.
    private static let codedFields: [(String, Calendar.Component)] = [
        ("NS.era", .era),
        ("NS.year", .year),
        ("NS.month", .month),
        ("NS.day", .day),
        ("NS.hour", .hour),
        ("NS.minute", .minute),
        ("NS.second", .second),
        ("NS.nanosecond", .nanosecond),
        ("NS.weekday", .weekday),
        ("NS.weekdayOrdinal", .weekdayOrdinal),
        ("NS.quarter", .quarter),
        ("NS.weekOfMonth", .weekOfMonth),
        ("NS.weekOfYear", .weekOfYear),
        ("NS.yearForWeekOfYear", .yearForWeekOfYear),
        ("NS.dayOfYear", .dayOfYear),
    ]

    public override init() {
        super.init()
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        super.init()
        for (key, field) in Self.codedFields where coder.containsValue(forKey: key) {
            components.setValue(coder.decodeInteger(forKey: key), for: field)
        }
        if coder.containsValue(forKey: "NS.leapMonth") {
            components.isLeapMonth = coder.decodeInteger(forKey: "NS.leapMonth") != 0
        }
        if coder.containsValue(forKey: "NS.repeatedDay") {
            components.isRepeatedDay = coder.decodeBool(forKey: "NS.repeatedDay")
        }
        do {
            if coder.containsValue(forKey: "NS.calendar") {
                guard let data = coder.decodeObject(of: NSData.self, forKey: "NS.calendar") else { return nil }
                components.calendar = try PropertyListDecoder().decode(Calendar.self, from: data as Data)
            }
            if coder.containsValue(forKey: "NS.timeZone") {
                guard let data = coder.decodeObject(of: NSData.self, forKey: "NS.timeZone") else { return nil }
                components.timeZone = try PropertyListDecoder().decode(TimeZone.self, from: data as Data)
            }
        } catch {
            coder.failWithError(error)
            return nil
        }
    }

    open func encode(with coder: NSCoder) {
        for (key, field) in Self.codedFields {
            if let value = components.value(for: field) {
                coder.encode(value, forKey: key)
            }
        }
        coder.encode(isLeapMonth ? 1 : 0, forKey: "NS.leapMonth")
        coder.encode(isRepeatedDay, forKey: "NS.repeatedDay")
        do {
            if let calendar {
                try Self.encodeArchiveValue(calendar, forKey: "NS.calendar", with: coder)
            }
            if let timeZone {
                try Self.encodeArchiveValue(timeZone, forKey: "NS.timeZone", with: coder)
            }
        } catch {
            coder.failWithError(error)
        }
    }

    private static func encodeArchiveValue<Value: Encodable>(
        _ value: Value, forKey key: String, with coder: NSCoder
    ) throws {
        let data = try PropertyListEncoder().encode(value)
        // A plain NSData is archived as a property-list leaf.
        let object = data.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
        coder.encode(object, forKey: key)
    }

    open class var supportsSecureCoding: Bool { true }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        components._bridgeToObjectiveC()
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSDateComponents else { return false }
        return comparisonComponents == other.comparisonComponents
    }

    open override var hash: Int { comparisonComponents.hashValue }

    private var comparisonComponents: DateComponents {
        var result = components
        result.isLeapMonth = isLeapMonth
        result.isRepeatedDay = isRepeatedDay
        return result
    }

    open var calendar: Calendar? {
        get { components.calendar }
        set { components.calendar = newValue }
    }

    open var timeZone: TimeZone? {
        get { components.timeZone }
        set { components.timeZone = newValue }
    }

    open var era: Int {
        get { components.era ?? NSDateComponentUndefined }
        set { components.era = newValue }
    }

    open var year: Int {
        get { components.year ?? NSDateComponentUndefined }
        set { components.year = newValue }
    }

    open var month: Int {
        get { components.month ?? NSDateComponentUndefined }
        set { components.month = newValue }
    }

    open var day: Int {
        get { components.day ?? NSDateComponentUndefined }
        set { components.day = newValue }
    }

    open var hour: Int {
        get { components.hour ?? NSDateComponentUndefined }
        set { components.hour = newValue }
    }

    open var minute: Int {
        get { components.minute ?? NSDateComponentUndefined }
        set { components.minute = newValue }
    }

    open var second: Int {
        get { components.second ?? NSDateComponentUndefined }
        set { components.second = newValue }
    }

    open var nanosecond: Int {
        get { components.nanosecond ?? NSDateComponentUndefined }
        set { components.nanosecond = newValue }
    }

    open var weekday: Int {
        get { components.weekday ?? NSDateComponentUndefined }
        set { components.weekday = newValue }
    }

    open var weekdayOrdinal: Int {
        get { components.weekdayOrdinal ?? NSDateComponentUndefined }
        set { components.weekdayOrdinal = newValue }
    }

    open var quarter: Int {
        get { components.quarter ?? NSDateComponentUndefined }
        set { components.quarter = newValue }
    }

    open var weekOfMonth: Int {
        get { components.weekOfMonth ?? NSDateComponentUndefined }
        set { components.weekOfMonth = newValue }
    }

    open var weekOfYear: Int {
        get { components.weekOfYear ?? NSDateComponentUndefined }
        set { components.weekOfYear = newValue }
    }

    open var yearForWeekOfYear: Int {
        get { components.yearForWeekOfYear ?? NSDateComponentUndefined }
        set { components.yearForWeekOfYear = newValue }
    }

    open var dayOfYear: Int {
        get { components.dayOfYear ?? NSDateComponentUndefined }
        set { components.dayOfYear = newValue }
    }

    open var isLeapMonth: Bool {
        get { components.isLeapMonth ?? false }
        set { components.isLeapMonth = newValue }
    }

    open var isRepeatedDay: Bool {
        get { components.isRepeatedDay ?? false }
        set { components.isRepeatedDay = newValue }
    }

    open var date: Date? { components.date }

    open var isValidDate: Bool { components.isValidDate }

    open func isValidDate(in calendar: Calendar) -> Bool {
        components.isValidDate(in: calendar)
    }

    open func value(forComponent unit: NSCalendar.Unit) -> Int {
        switch unit {
        case .era: return era
        case .year: return year
        case .month: return month
        case .day: return day
        case .hour: return hour
        case .minute: return minute
        case .second: return second
        case .nanosecond: return nanosecond
        case .weekday: return weekday
        case .weekdayOrdinal: return weekdayOrdinal
        case .quarter: return quarter
        case .weekOfMonth: return weekOfMonth
        case .weekOfYear: return weekOfYear
        case .yearForWeekOfYear: return yearForWeekOfYear
        case .dayOfYear: return dayOfYear
        case .isLeapMonth: return isLeapMonth ? 1 : 0
        case .isRepeatedDay: return isRepeatedDay ? 1 : 0
        default: return NSDateComponentUndefined
        }
    }

    open func setValue(_ value: Int, forComponent unit: NSCalendar.Unit) {
        switch unit {
        case .era: era = value
        case .year: year = value
        case .month: month = value
        case .day: day = value
        case .hour: hour = value
        case .minute: minute = value
        case .second: second = value
        case .nanosecond: nanosecond = value
        case .weekday: weekday = value
        case .weekdayOrdinal: weekdayOrdinal = value
        case .quarter: quarter = value
        case .weekOfMonth: weekOfMonth = value
        case .weekOfYear: weekOfYear = value
        case .yearForWeekOfYear: yearForWeekOfYear = value
        case .dayOfYear: dayOfYear = value
        case .isLeapMonth: isLeapMonth = value != 0
        case .isRepeatedDay: isRepeatedDay = value != 0
        default: break
        }
    }

    @available(iOS, introduced: 2.0, deprecated: 7.0)
    open func week() -> Int { weekOfYear }

    @available(iOS, introduced: 2.0, deprecated: 7.0)
    open func setWeek(_ v: Int) {
        weekOfYear = v
    }
}

extension NSDateComponents: _HasCustomAnyHashableRepresentation {
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(components)
    }
}

public let NSDateComponentUndefined = Int.max

@available(iOS, introduced: 2.0, deprecated: 8.0)
@available(macOS, introduced: 10.4, deprecated: 10.10)
public let NSUndefinedDateComponent = NSDateComponentUndefined
