// SPDX-License-Identifier: Apache-2.0
// The class DateFormatter, from https://developer.apple.com/documentation/foundation/dateformatter
// and the pages of its members (docs/spec/Foundation/DateFormatter.md). Its enumerations Style
// and Behavior, and the NSRange it takes, are the C types of _FoundationCShims'
// NashiFormatterTypes.h. Only the coding members carry a selector, since Date, Locale, TimeZone
// and Calendar convert to no Objective-C object on the target.
//
// What the formatter keeps, and the ICU format that makes and reads its texts, are in
// DateFormatterState.swift and ICUDateFormatter.swift of ThirdParty/swift-corelibs-foundation.
//
// Compiled into FoundationEssentials (Sources/ObjCRuntime/build-frameworks, ESSENTIALS_SOURCES),
// where the payload of `JSONEncoder.DateEncodingStrategy.formatted(_:)` and
// `JSONDecoder.DateDecodingStrategy.formatted(_:)` is declared (ADR-0092).

import ObjectiveC
import _NashiFormatterTypes
internal import _FoundationICU
internal import Synchronization
internal import NashiRuntime

@objc(NSDateFormatter)
open class DateFormatter: Formatter, @unchecked Sendable {
    public typealias Style = __NSDateFormatterStyle

    public typealias Behavior = __NSDateFormatterBehavior

    private let state = Mutex(DateFormatterState())

    public override init() {
        super.init()
        let behavior = DateFormatter.defaultFormatterBehavior
        held { $0.formatterBehavior = behavior }
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        precondition(coder.allowsKeyedCoding, "DateFormatter requires keyed coding")
        let object = coder.decodeObject(forKey: Archive.key)
        let attributes: [String: Any]?
        if let bridge = coder as? any KeyedCodingAttributeDecoder {
            attributes = bridge.decodedAttributes(object)
        } else {
            attributes = object as? [String: Any]
        }
        guard let attributes else { return nil }
        let settings = Archive.settings(from: attributes)
        super.init()
        held { $0 = settings }
    }

    @objc(encodeWithCoder:)
    open override func encode(with coder: NSCoder) {
        precondition(coder.allowsKeyedCoding, "DateFormatter requires keyed coding")
        let attributes = held { Archive.attributes(from: $0) }
        if let bridge = coder as? any KeyedCodingAttributeEncoder {
            coder.encode(bridge.encodedAttributes(attributes), forKey: Archive.key)
        } else {
            coder.encode(attributes, forKey: Archive.key)
        }
    }

    /// A new formatter with the same settings.
    open override func copy(with zone: NSZone? = nil) -> Any {
        copyOfSettings()
    }

    func held<T>(_ body: (inout DateFormatterState) -> T) -> T {
        state.withLock { body(&$0) }
    }

    open func string(from date: Date) -> String {
        held { $0.string(from: date) }
    }

    open func date(from string: String) -> Date? {
        held { $0.date(from: string) }
    }

    /// U: the error of a text that holds no date is NSCocoaErrorDomain 2048 and leaves the range
    /// as it was (`getObjectValue_failure_throws`, `getObjectValue_failure_range`): CocoaError's
    /// `formatting`, which converts to that NSError.
    open func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String, range rangep: UnsafeMutablePointer<NSRange>?) throws {
        let text = Array(string.utf16)
        let range = rangep.map { $0.pointee.location..<($0.pointee.location + $0.pointee.length) } ?? 0..<text.count
        guard range.lowerBound >= 0, range.upperBound <= text.count else {
            fatalError("DateFormatter.getObjectValue(_:for:range:): the range \(range) lies outside a text of \(text.count) UTF-16 code units")
        }
        let (date, used) = held { $0.formatter().parse(Array(text[range])) }
        guard let date else {
            throw CocoaError(.formatting)
        }
        rangep?.pointee.length = used
        obj?.pointee = date as AnyObject
    }

    /// The text a new formatter of behavior 10.4 with the two styles gives [ls].
    open class func localizedString(from date: Date, dateStyle dstyle: DateFormatter.Style, timeStyle tstyle: DateFormatter.Style) -> String {
        text(from: date, dateStyle: dstyle, timeStyle: tstyle)
    }

    open func setLocalizedDateFormatFromTemplate(_ dateFormatTemplate: String) {
        takeDateFormat(fromTemplate: dateFormatTemplate)
    }

    open class func dateFormat(fromTemplate tmplate: String, options opts: Int, locale: Locale?) -> String? {
        ICUDateFormatter.pattern(fromTemplate: tmplate, localeIdentifier: locale?.identifier ?? "")
    }

    private static let storedDefaultBehavior = Mutex(Behavior.behavior10_4)

    /// U: on iOS `default` stands for `behavior10_4`, which is what reads back after it is
    /// assigned (`defaultFormatterBehavior_set_other_value`, `formatterBehavior_set_default_case`).
    private static func stored(_ behavior: Behavior) -> Behavior {
        behavior == .default ? .behavior10_4 : behavior
    }

    open class var defaultFormatterBehavior: DateFormatter.Behavior {
        get { storedDefaultBehavior.withLock { $0 } }
        set { storedDefaultBehavior.withLock { $0 = stored(newValue) } }
    }

    open var formatterBehavior: DateFormatter.Behavior {
        get { held { $0.formatterBehavior } }
        set { held { $0.formatterBehavior = DateFormatter.stored(newValue) } }
    }

    open var dateStyle: DateFormatter.Style {
        get { held { $0.dateStyle } }
        set { held { $0.setDateStyle(newValue) } }
    }

    open var timeStyle: DateFormatter.Style {
        get { held { $0.timeStyle } }
        set { held { $0.setTimeStyle(newValue) } }
    }

    open var dateFormat: String! {
        get { held { $0.dateFormat } }
        set { held { $0.setDateFormat(newValue) } }
    }

    open var formattingContext: Formatter.Context {
        get { held { $0.formattingContext } }
        set { held { $0.assignedFormattingContext = newValue } }
    }

    open var calendar: Calendar! {
        get { held { $0.calendar } }
        set { held { $0.assignedCalendar = newValue } }
    }

    open var defaultDate: Date? {
        get { held { $0.defaultDate } }
        set { held { $0.defaultDate = newValue } }
    }

    open var locale: Locale! {
        get { held { $0.locale } }
        set { held { $0.assignedLocale = newValue } }
    }

    open var timeZone: TimeZone! {
        get { held { $0.timeZone } }
        set { held { $0.assignedTimeZone = newValue } }
    }

    open var twoDigitStartDate: Date? {
        get { held { $0.twoDigitStartDate } }
        set { held { $0.assignedTwoDigitStartDate = newValue } }
    }

    open var gregorianStartDate: Date? {
        get { held { $0.gregorianStartDate } }
        set { held { $0.assignedGregorianStartDate = newValue } }
    }

    open var isLenient: Bool {
        get { held { $0.isLenient } }
        set { held { $0.assignedLenient = newValue } }
    }

    open var doesRelativeDateFormatting: Bool {
        get { held { $0.doesRelativeDateFormatting } }
        set { held { $0.doesRelativeDateFormatting = newValue } }
    }

    open var generatesCalendarDates: Bool {
        get { held { $0.generatesCalendarDates } }
        set { held { $0.generatesCalendarDates = newValue } }
    }

    open var amSymbol: String! {
        get { held { $0.dayPeriod(0) } }
        set { held { $0.setDayPeriod(0, newValue) } }
    }

    open var pmSymbol: String! {
        get { held { $0.dayPeriod(1) } }
        set { held { $0.setDayPeriod(1, newValue) } }
    }

    open var weekdaySymbols: [String]! {
        get { held { $0.symbols(.weekdays) } }
        set { held { $0.setSymbols(.weekdays, newValue) } }
    }

    open var shortWeekdaySymbols: [String]! {
        get { held { $0.symbols(.shortWeekdays) } }
        set { held { $0.setSymbols(.shortWeekdays, newValue) } }
    }

    open var veryShortWeekdaySymbols: [String]! {
        get { held { $0.symbols(.veryShortWeekdays) } }
        set { held { $0.setSymbols(.veryShortWeekdays, newValue) } }
    }

    open var standaloneWeekdaySymbols: [String]! {
        get { held { $0.symbols(.standaloneWeekdays) } }
        set { held { $0.setSymbols(.standaloneWeekdays, newValue) } }
    }

    open var shortStandaloneWeekdaySymbols: [String]! {
        get { held { $0.symbols(.shortStandaloneWeekdays) } }
        set { held { $0.setSymbols(.shortStandaloneWeekdays, newValue) } }
    }

    open var veryShortStandaloneWeekdaySymbols: [String]! {
        get { held { $0.symbols(.veryShortStandaloneWeekdays) } }
        set { held { $0.setSymbols(.veryShortStandaloneWeekdays, newValue) } }
    }

    open var monthSymbols: [String]! {
        get { held { $0.symbols(.months) } }
        set { held { $0.setSymbols(.months, newValue) } }
    }

    open var shortMonthSymbols: [String]! {
        get { held { $0.symbols(.shortMonths) } }
        set { held { $0.setSymbols(.shortMonths, newValue) } }
    }

    open var veryShortMonthSymbols: [String]! {
        get { held { $0.symbols(.veryShortMonths) } }
        set { held { $0.setSymbols(.veryShortMonths, newValue) } }
    }

    open var standaloneMonthSymbols: [String]! {
        get { held { $0.symbols(.standaloneMonths) } }
        set { held { $0.setSymbols(.standaloneMonths, newValue) } }
    }

    open var shortStandaloneMonthSymbols: [String]! {
        get { held { $0.symbols(.shortStandaloneMonths) } }
        set { held { $0.setSymbols(.shortStandaloneMonths, newValue) } }
    }

    open var veryShortStandaloneMonthSymbols: [String]! {
        get { held { $0.symbols(.veryShortStandaloneMonths) } }
        set { held { $0.setSymbols(.veryShortStandaloneMonths, newValue) } }
    }

    open var quarterSymbols: [String]! {
        get { held { $0.symbols(.quarters) } }
        set { held { $0.setSymbols(.quarters, newValue) } }
    }

    open var shortQuarterSymbols: [String]! {
        get { held { $0.symbols(.shortQuarters) } }
        set { held { $0.setSymbols(.shortQuarters, newValue) } }
    }

    open var standaloneQuarterSymbols: [String]! {
        get { held { $0.symbols(.standaloneQuarters) } }
        set { held { $0.setSymbols(.standaloneQuarters, newValue) } }
    }

    open var shortStandaloneQuarterSymbols: [String]! {
        get { held { $0.symbols(.shortStandaloneQuarters) } }
        set { held { $0.setSymbols(.shortStandaloneQuarters, newValue) } }
    }

    open var eraSymbols: [String]! {
        get { held { $0.symbols(.eras) } }
        set { held { $0.setSymbols(.eras, newValue) } }
    }

    open var longEraSymbols: [String]! {
        get { held { $0.symbols(.longEras) } }
        set { held { $0.setSymbols(.longEras, newValue) } }
    }
}

private extension DateFormatter {
    // docs/spec/Foundation/DateFormatter.md, Coding observations.
    enum Archive {
        static let key = "NS.attributes"

        private static let contexts: [Context] = [
            .unknown, .dynamic, .standalone, .listItem, .beginningOfSentence, .middleOfSentence,
        ]

        // See the context integer mapping in the DateFormatter memo.
        private static func archivedContext(_ context: Context) -> Int {
            switch context {
            case .unknown: return Int(UDISPCTX_CAPITALIZATION_NONE.rawValue)
            case .dynamic: return -1
            default: return context.icuContext.map { Int($0.rawValue) } ?? 0
            }
        }

        private static func key(for symbols: ICUDateFormatter.Symbols) -> String {
            symbols.rawValue.dropLast() + "Symbols"
        }

        static func attributes(from settings: DateFormatterState) -> [String: Any] {
            var attributes: [String: Any] = ["formatterBehavior": settings.formatterBehavior.rawValue]
            if settings.dateStyle != .none { attributes["dateStyle"] = settings.dateStyle.rawValue }
            if settings.timeStyle != .none { attributes["timeStyle"] = settings.timeStyle.rawValue }
            if let context = settings.assignedFormattingContext {
                attributes["formattingContext"] = archivedContext(context)
            }
            if settings.doesRelativeDateFormatting { attributes["doesRelativeDateFormatting"] = true }
            if settings.generatesCalendarDates { attributes["generatesCalendarDates"] = true }
            attributes["dateFormat"] = settings.format
            attributes["locale"] = settings.assignedLocale
            attributes["calendar"] = settings.assignedCalendar
            attributes["timeZone"] = settings.assignedTimeZone
            attributes["lenient"] = settings.assignedLenient
            attributes["AMSymbol"] = settings.assignedDayPeriods[0]
            attributes["PMSymbol"] = settings.assignedDayPeriods[1]
            attributes["defaultDate"] = settings.defaultDate
            attributes["twoDigitStartDate"] = settings.assignedTwoDigitStartDate
            attributes["gregorianStartDate"] = settings.assignedGregorianStartDate
            for (kind, symbols) in settings.assignedSymbols {
                attributes[key(for: kind)] = symbols
            }
            return attributes
        }

        static func settings(from attributes: [String: Any]) -> DateFormatterState {
            var settings = DateFormatterState()
            if let raw = attributes["dateStyle"] as? UInt, let style = Style(rawValue: raw) {
                settings.dateStyle = style
            }
            if let raw = attributes["timeStyle"] as? UInt, let style = Style(rawValue: raw) {
                settings.timeStyle = style
            }
            if let raw = attributes["formattingContext"] as? Int {
                let context = Int(Int32(truncatingIfNeeded: raw))
                settings.assignedFormattingContext = contexts.first { archivedContext($0) == context } ?? .unknown
            }
            if let raw = attributes["formatterBehavior"] as? UInt, let behavior = Behavior(rawValue: raw) {
                settings.formatterBehavior = DateFormatter.stored(behavior)
            }
            settings.doesRelativeDateFormatting = attributes["doesRelativeDateFormatting"] as? Bool ?? false
            settings.generatesCalendarDates = attributes["generatesCalendarDates"] as? Bool ?? false
            settings.setDateFormat(attributes["dateFormat"] as? String)
            settings.assignedLocale = attributes["locale"] as? Locale
            settings.assignedCalendar = attributes["calendar"] as? Calendar
            settings.assignedTimeZone = attributes["timeZone"] as? TimeZone
            settings.assignedLenient = attributes["lenient"] as? Bool
            for kind in ICUDateFormatter.Symbols.allCases {
                settings.setSymbols(kind, attributes[key(for: kind)] as? [String])
            }
            settings.setDayPeriod(0, attributes["AMSymbol"] as? String)
            settings.setDayPeriod(1, attributes["PMSymbol"] as? String)
            settings.defaultDate = attributes["defaultDate"] as? Date
            settings.assignedTwoDigitStartDate = attributes["twoDigitStartDate"] as? Date
            settings.assignedGregorianStartDate = attributes["gregorianStartDate"] as? Date
            return settings
        }
    }
}
