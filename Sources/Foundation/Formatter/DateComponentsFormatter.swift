// SPDX-License-Identifier: Apache-2.0

import ObjectiveC
import FoundationEssentials

@objc(NSDateComponentsFormatter)
open class DateComponentsFormatter: Formatter, @unchecked Sendable {
    public typealias UnitsStyle = __NSDateComponentsFormatterUnitsStyle

    public struct ZeroFormattingBehavior: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt

        public init(rawValue: UInt) { self.rawValue = rawValue }
        public init() { self.init(rawValue: 0) }

        public static let `default` = Self(rawValue: 1)
        public static let dropLeading = Self(rawValue: 2)
        public static let dropMiddle = Self(rawValue: 4)
        public static let dropTrailing = Self(rawValue: 8)
        public static let dropAll: Self = [.dropLeading, .dropMiddle, .dropTrailing]
        public static let pad = Self(rawValue: 1 << 16)
    }

    open var allowedUnits: NSCalendar.Unit = [] {
        didSet {
            precondition(allowedUnits.isSubset(of: Self.allUnits), "Unsupported duration unit")
        }
    }

    open var allowsFractionalUnits = false
    open var calendar: Calendar? = .autoupdatingCurrent
    open var collapsesLargestUnit = false
    open var includesApproximationPhrase = false
    open var includesTimeRemainingPhrase = false
    open var maximumUnitCount = 0
    open var unitsStyle: UnitsStyle = .positional {
        didSet {
            precondition(Self.isSupported(unitsStyle), "Unsupported duration units style")
        }
    }
    open var zeroFormattingBehavior: ZeroFormattingBehavior = .default
    open var formattingContext: Formatter.Context = .unknown
    open var referenceDate: Date?

    public override init() { super.init() }

    public required init?(coder: NSCoder) {
        super.init()
        guard coder.allowsKeyedCoding,
              let style = UnitsStyle(rawValue: coder.decodeInteger(forKey: "NS.unitsStyle")),
              Self.isSupported(style)
        else { return nil }
        let units = NSCalendar.Unit(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "NS.allowedUnits")))
        guard units.isSubset(of: Self.allUnits) else { return nil }
        allowedUnits = units
        unitsStyle = style
        zeroFormattingBehavior = .init(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "NS.zeroFormattingBehavior")))
        maximumUnitCount = coder.decodeInteger(forKey: "NS.maximumUnitCount")
        allowsFractionalUnits = coder.decodeBool(forKey: "NS.allowsFractionalUnits")
        collapsesLargestUnit = coder.decodeBool(forKey: "NS.collapsesLargestUnit")
        includesApproximationPhrase = coder.decodeBool(forKey: "NS.includesApproximationPhrase")
        includesTimeRemainingPhrase = coder.decodeBool(forKey: "NS.includesTimeRemainingPhrase")
        if coder.containsValue(forKey: "NS.calendar") {
            calendar = coder.decodeObject(of: NSCalendar.self, forKey: "NS.calendar")?.value
        } else {
            calendar = nil
        }
    }

    open override func encode(with coder: NSCoder) {
        precondition(coder.allowsKeyedCoding)
        coder.encode(unitsStyle.rawValue, forKey: "NS.unitsStyle")
        coder.encode(Int(bitPattern: allowedUnits.rawValue), forKey: "NS.allowedUnits")
        if zeroFormattingBehavior != .default {
            coder.encode(Int(bitPattern: zeroFormattingBehavior.rawValue), forKey: "NS.zeroFormattingBehavior")
        }
        if maximumUnitCount != 0 { coder.encode(maximumUnitCount, forKey: "NS.maximumUnitCount") }
        if allowsFractionalUnits { coder.encode(true, forKey: "NS.allowsFractionalUnits") }
        if collapsesLargestUnit { coder.encode(true, forKey: "NS.collapsesLargestUnit") }
        if includesApproximationPhrase { coder.encode(true, forKey: "NS.includesApproximationPhrase") }
        if includesTimeRemainingPhrase { coder.encode(true, forKey: "NS.includesTimeRemainingPhrase") }
        coder.encode(calendar.map { NSCalendar($0) }, forKey: "NS.calendar")
    }

    open override func copy(with zone: NSZone? = nil) -> Any {
        let result = DateComponentsFormatter()
        result.allowedUnits = allowedUnits
        result.unitsStyle = unitsStyle
        result.zeroFormattingBehavior = zeroFormattingBehavior
        result.maximumUnitCount = maximumUnitCount
        result.allowsFractionalUnits = allowsFractionalUnits
        result.collapsesLargestUnit = collapsesLargestUnit
        result.includesApproximationPhrase = includesApproximationPhrase
        result.includesTimeRemainingPhrase = includesTimeRemainingPhrase
        result.calendar = calendar
        return result
    }

    open func string(from components: DateComponents) -> String? {
        let start = Self.calendarDate(referenceDate ?? Self.epoch)
        let calendar = components.calendar ?? durationCalendar
        var components = components
        // Calendar arithmetic treats these as offsets. Subsecond components do
        // not participate in duration formatting.
        components.nanosecond = nil
        let additionalOffsets: [Calendar.Component] = [
            .era, .yearForWeekOfYear, .weekOfYear, .weekdayOrdinal, .dayOfYear, .weekday
        ]
        let clockSeconds = Double(components.hour ?? 0) * 3600
            + Double(components.minute ?? 0) * 60 + Double(components.second ?? 0)
        var civil = components
        civil.hour = nil
        civil.minute = nil
        civil.second = nil
        let civilFields = DurationUnit.allCases.filter { $0 < .hour }.map(\.component) + additionalOffsets
        let offsets = civilFields.compactMap { field -> (Calendar.Component, Int)? in
            guard let offset = civil.value(for: field), offset != 0 else { return nil }
            return (field, offset)
        }
        var cappedEnd: Date?
        for (field, offset) in offsets {
            let range = Date.validCalendarRange
            let boundary = offset < 0 ? range.lowerBound : range.upperBound
            let clockMovesTowardBoundary = offset < 0 ? clockSeconds <= 0 : clockSeconds >= 0
            let canCap = offsets.count == 1 && clockMovesTowardBoundary
                && (field == .year || field == .month)
            let fitsCalendarAddition = Int32(exactly: offset) != nil
            guard canCap || !fitsCalendarAddition else { continue }
            guard let limit = calendar.dateComponents([field], from: start, to: boundary).value(for: field)
            else {
                if fitsCalendarAddition { continue }
                return nil
            }
            if canCap && (offset < 0 ? offset < limit : offset > limit) {
                cappedEnd = boundary
            } else if !fitsCalendarAddition {
                guard Int32(exactly: limit) != nil else { return nil }
                civil.setValue(limit + (offset < 0 ? -1 : 1), for: field)
            }
        }
        guard let end = cappedEnd ?? calendar.date(byAdding: civil, to: start)?.addingTimeInterval(clockSeconds)
        else { return nil }
        let units = DurationUnit.allCases.filter { unit in
            if !allowedUnits.isEmpty { return allowedUnits.contains(unit.flag) }
            if components.value(for: unit.component) != nil { return true }
            return (unit == .week && components.weekOfYear != nil) || (unit == .day && components.weekday != nil)
        }
        guard !units.isEmpty else { return nil }
        return format(from: start, to: end, calendar: calendar, units: units)
    }

    open override func string(for obj: Any?) -> String? {
        guard let obj else { return nil }
        if let components = obj as? DateComponents { return string(from: components) }
        if let components = obj as? NSDateComponents { return string(from: components as DateComponents) }
        preconditionFailure("Expected date components")
    }

    open func string(from startDate: Date, to endDate: Date) -> String? {
        format(from: startDate, to: endDate, calendar: durationCalendar)
    }

    open func string(from ti: TimeInterval) -> String? {
        precondition(ti.isFinite, "Expected a finite time interval")
        let start = Self.calendarDate(referenceDate ?? Self.epoch)
        let end = start.addingTimeInterval(ti.rounded(.towardZero))
        // Calendar caps distant dates, but an interval beyond the positive
        // signed whole-second range formats as zero.
        let endpoint = ti >= Double(Int64.max) ? start : end
        return format(from: start, to: endpoint, calendar: durationCalendar)
    }

    open class func localizedString(from components: DateComponents, unitsStyle: UnitsStyle) -> String? {
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = unitsStyle
        return formatter.string(from: components)
    }

    open func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String,
                             errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool {
        // Parsing always fails and leaves both outputs untouched (docs/spec/Foundation/DateComponentsFormatter.md, U21).
        false
    }

    private static func isSupported(_ style: UnitsStyle) -> Bool {
        switch style {
        case .positional, .abbreviated, .short, .full, .spellOut, .brief: true
        @unknown default: false
        }
    }

    private static let epoch = Date(timeIntervalSinceReferenceDate: 0)
    private static let allUnits = NSCalendar.Unit(DurationUnit.allCases.map(\.flag))

    private var durationCalendar: Calendar {
        if let calendar { return calendar }
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "en_US_POSIX")
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    private static func shouldCollapse(_ leading: DurationUnit, with next: DurationAmount,
                                       through end: Date, calendar: Calendar) -> Bool {
        let remainder = next.value
        switch (leading, next.unit) {
        case (.year, .month): return (1...2).contains(remainder)
        case (.year, .week): return (1...7).contains(remainder)
        case (.month, .week): return remainder == 1
        case (.month, .day):
            guard remainder > 0,
                  let days = calendar.range(of: .day, in: .month, for: end)?.count
            else { return false }
            let openingWindow = (days + 9) / 10
            let closingWindow = openingWindow - 2
            return remainder <= openingWindow || (closingWindow > 0 && days - remainder <= closingWindow)
        case (.year, .day):
            guard remainder > 0,
                  let days = calendar.range(of: .dayOfYear, in: .year, for: end)?.count
            else { return false }
            let remainingDays = days - remainder
            return remainder <= (days + 9) / 10 || (remainingDays >= 0 && remainingDays < days / 10)
        case (_, .hour): return remainder < 3 || (22...24).contains(remainder)
        case (_, .minute), (_, .second):
            return remainder < 6 || (55...60).contains(remainder)
        default: return false
        }
    }

    // The non-finite endpoint probes place NaN with the lower calendar limit.
    private static func calendarDate(_ date: Date) -> Date {
        let interval = date.timeIntervalSinceReferenceDate
        if interval.isFinite { return date }
        return interval == .infinity ? Date.validCalendarRange.upperBound : Date.validCalendarRange.lowerBound
    }

    private func format(from firstDate: Date, to secondDate: Date, calendar: Calendar,
                        units selectedUnits: [DurationUnit]? = nil) -> String? {
        let first = Self.calendarDate(firstDate)
        let second = Self.calendarDate(secondDate)
        let negative = second < first
        let start = min(first, second).capped
        let end = max(first, second).capped
        var units = selectedUnits ?? DurationUnit.allCases.filter {
            allowedUnits.isEmpty || allowedUnits.contains($0.flag)
        }
        let style = unitsStyle
        if style == .positional {
            precondition(units.last!.rawValue - units[0].rawValue + 1 == units.count,
                         "Specifying positional units with gaps is ambiguous")
        }
        func amounts(_ units: [DurationUnit], through end: Date) -> [DurationAmount] {
            let components = calendar.dateComponents(Set(units.map(\.component)), from: start, to: end)
            return units.map { DurationAmount(unit: $0, value: components.value(for: $0.component) ?? 0) }
        }
        var values = amounts(units, through: end)

        if collapsesLargestUnit,
           let leading = values.firstIndex(where: { $0.value != 0 }),
           leading + 1 < values.count, values[leading].value == 1,
           Self.shouldCollapse(values[leading].unit, with: values[leading + 1], through: end, calendar: calendar) {
            let collapsed = amounts(Array(units.dropFirst(leading + 1)), through: end)
            units.remove(at: leading)
            values.replaceSubrange(leading..., with: collapsed)
        }

        let flags = zeroFormattingBehavior
        let drops: ZeroFormattingBehavior
        if flags.contains(.default) {
            let explicit = flags.intersection(.dropAll)
            drops = explicit.isEmpty && !flags.contains(.pad)
                ? (style == .positional ? .dropLeading : .dropAll) : explicit
        } else {
            drops = flags.intersection(.dropAll)
        }
        func visible(_ values: [DurationAmount]) -> [DurationAmount] {
            guard !drops.isEmpty else { return values }
            guard let first = values.firstIndex(where: { $0.value != 0 }),
                  let last = values.lastIndex(where: { $0.value != 0 })
            else { return Array(values.suffix(1)) }
            return values.enumerated().compactMap { index, amount in
                guard amount.value == 0 else { return amount }
                if index > last && drops.contains(.dropTrailing) { return nil }
                if index != values.count - 1 && drops.contains(.dropMiddle) { return nil }
                if index < first && drops.contains(.dropLeading) { return nil }
                return amount
            }
        }
        var displayed = visible(values)
        if maximumUnitCount > 0 && displayed.count > maximumUnitCount {
            let smallest = displayed[maximumUnitCount - 1].unit
            var retained = DateComponents()
            var complete = DateComponents()
            for amount in values {
                complete.setValue(amount.value, for: amount.unit.component)
                if amount.unit <= smallest { retained.setValue(amount.value, for: amount.unit.component) }
            }
            if let cutoff = calendar.date(byAdding: retained, to: start),
               let full = calendar.date(byAdding: complete, to: start),
               let next = calendar.date(byAdding: smallest.component, value: 1, to: cutoff),
               full.timeIntervalSince(cutoff) >= next.timeIntervalSince(cutoff) / 2 {
                displayed = visible(amounts(units.filter { $0 <= smallest }, through: next))
            } else {
                displayed = Array(displayed.prefix(maximumUnitCount))
            }
        }

        let locale = calendar.locale.flatMap { $0.identifier.isEmpty ? nil : $0 } ?? .current
        let phrases = includesApproximationPhrase || includesTimeRemainingPhrase
        let renderer = DurationText(locale: locale, style: phrases && style == .positional ? .abbreviated : style)
        guard var text = renderer.render(displayed, pad: flags.contains(.pad), negative: negative) else { return nil }
        if phrases && locale.language.characterDirection == .rightToLeft {
            text = "\u{2068}" + text + "\u{2069}"
        }
        if includesApproximationPhrase { text = "About " + text }
        if includesTimeRemainingPhrase { text += " remaining" }
        return text
    }
}
