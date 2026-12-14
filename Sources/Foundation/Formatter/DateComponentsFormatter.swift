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
    open var unitsStyle: UnitsStyle = .positional
    open var zeroFormattingBehavior: ZeroFormattingBehavior = .default
    open var formattingContext: Formatter.Context = .unknown
    open var referenceDate: Date?

    public override init() { super.init() }

    public required init?(coder: NSCoder) {
        super.init()
        guard coder.allowsKeyedCoding,
              let style = UnitsStyle(rawValue: coder.decodeInteger(forKey: "unitsStyle"))
        else { return nil }
        let units = NSCalendar.Unit(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "allowedUnits")))
        guard units.isSubset(of: Self.allUnits) else { return nil }
        allowedUnits = units
        unitsStyle = style
        zeroFormattingBehavior = .init(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "zeroFormattingBehavior")))
        maximumUnitCount = coder.decodeInteger(forKey: "maximumUnitCount")
        let options = ArchiveOptions(rawValue: coder.decodeInteger(forKey: "options"))
        allowsFractionalUnits = options.contains(.fractional)
        collapsesLargestUnit = options.contains(.collapse)
        includesApproximationPhrase = options.contains(.approximation)
        includesTimeRemainingPhrase = options.contains(.remaining)
        calendar = coder.decodeObject(of: NSCalendar.self, forKey: "calendar")?.value
    }

    open override func encode(with coder: NSCoder) {
        precondition(coder.allowsKeyedCoding)
        coder.encode(unitsStyle.rawValue, forKey: "unitsStyle")
        coder.encode(Int(bitPattern: allowedUnits.rawValue), forKey: "allowedUnits")
        let zeroBehavior = zeroFormattingBehavior == .default ? [] : zeroFormattingBehavior
        coder.encode(Int(bitPattern: zeroBehavior.rawValue), forKey: "zeroFormattingBehavior")
        coder.encode(maximumUnitCount, forKey: "maximumUnitCount")
        var options: ArchiveOptions = []
        if allowsFractionalUnits { options.insert(.fractional) }
        if collapsesLargestUnit { options.insert(.collapse) }
        if includesApproximationPhrase { options.insert(.approximation) }
        if includesTimeRemainingPhrase { options.insert(.remaining) }
        coder.encode(options.rawValue, forKey: "options")
        coder.encode(calendar.map(NSCalendar.init), forKey: "calendar")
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
        let calendar = durationCalendar
        let start = referenceDate ?? Self.epoch
        var components = components
        // Calendar arithmetic treats these as offsets. Subsecond components do
        // not participate in duration formatting.
        components.nanosecond = nil
        let additionalOffsets: [Calendar.Component] = [
            .era, .yearForWeekOfYear, .weekOfYear, .weekdayOrdinal, .dayOfYear, .weekday
        ]
        let offsets = DurationUnit.allCases.map(\.component) + additionalOffsets
        guard start.isValidForEnumeration,
              offsets.allSatisfy({ field in
                  components.value(for: field).map { Int32(exactly: $0) != nil } ?? true
              }),
              let end = calendar.date(byAdding: components, to: start)
        else { return nil }
        var smallest: DurationUnit?
        if allowedUnits.isEmpty {
            smallest = DurationUnit.allCases.last { components.value(for: $0.component) != nil }
            if components.weekOfYear != nil { smallest = max(smallest ?? .week, .week) }
            if components.weekday != nil { smallest = max(smallest ?? .day, .day) }
            guard smallest != nil else { return nil }
        }
        return format(from: start, to: end, calendar: calendar, through: smallest ?? .second)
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
        guard ti.isFinite else { return nil }
        let start = referenceDate ?? Self.epoch
        return format(from: start, to: start.addingTimeInterval(ti.rounded(.towardZero)), calendar: durationCalendar)
    }

    open class func localizedString(from components: DateComponents, unitsStyle: UnitsStyle) -> String? {
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = unitsStyle
        return formatter.string(from: components)
    }

    open func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String,
                             errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool {
        false
    }

    private struct ArchiveOptions: OptionSet {
        let rawValue: Int

        static let fractional = Self(rawValue: 1 << 0)
        static let collapse = Self(rawValue: 1 << 1)
        static let approximation = Self(rawValue: 1 << 2)
        static let remaining = Self(rawValue: 1 << 3)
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

    private func format(from first: Date, to second: Date, calendar: Calendar,
                        through lastUnit: DurationUnit = .second) -> String? {
        guard first.isValidForEnumeration, second.isValidForEnumeration else { return nil }
        let negative = second < first
        let start = min(first, second)
        let end = max(first, second)
        var units = DurationUnit.allCases.filter {
            allowedUnits.isEmpty ? $0 <= lastUnit : allowedUnits.contains($0.flag)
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

        // Collapse a single leading unit near either end of the next unit's
        // range. The exact transitions still need oracle coverage.
        if collapsesLargestUnit,
           let leading = values.firstIndex(where: { $0.value != 0 }),
           leading + 1 < values.count, values[leading].value == 1,
           values[leading].unit >= .day {
            let smaller = values[leading + 1].unit
            let collapsed = amounts(Array(units.dropFirst(leading + 1)), through: end)
            let one = calendar.date(byAdding: values[leading].unit.component, value: 1, to: start)
            if let one {
                let scale = calendar.dateComponents([smaller.component], from: start, to: one)
                    .value(for: smaller.component) ?? 0
                let remainder = values[leading + 1].value
                if scale > 0 && (Double(remainder) < Double(scale) * 0.1 || Double(remainder) > Double(scale) * 0.9) {
                    units.remove(at: leading)
                    values.replaceSubrange(leading..., with: collapsed)
                }
            }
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
        if includesApproximationPhrase { text = "About " + text }
        if includesTimeRemainingPhrase { text += " remaining" }
        return text
    }
}
