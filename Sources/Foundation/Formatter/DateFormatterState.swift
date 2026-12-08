// SPDX-License-Identifier: Apache-2.0
// What a DateFormatter keeps (DateFormatter.swift): the values assigned to it, nil for a
// property nobody assigned or that was assigned nil, and the ICU format made from them
// (ICUDateFormatter.swift), made again after any change. Adapted from what Apple's
// swiftlang/swift-corelibs-foundation keeps (Sources/Foundation/DateFormatter.swift, the type
// State) and from the defaults of Sources/CoreFoundation/CFDateFormatter.c, both at the pin of
// ICUDateFormatter.swift.

@_spi(SwiftCorelibsFoundation) import FoundationEssentials
import FoundationInternationalization
internal import NashiRuntime

struct DateFormatterState {
    private var made: ICUDateFormatter?

    var dateStyle: DateFormatter.Style = .none { didSet { made = nil } }
    var timeStyle: DateFormatter.Style = .none { didSet { made = nil } }
    private var format: String? { didSet { made = nil } }
    /// The format was assigned before relative formatting was switched on; see
    /// ICUDateFormatSettings.formatLeftOut.
    private var formatLeftOut = false { didSet { made = nil } }
    private(set) var doesRelativeDateFormatting = false { didSet { made = nil } }
    var assignedLocale: Locale? { didSet { made = nil } }
    var assignedTimeZone: TimeZone? { didSet { made = nil } }
    var assignedCalendar: Calendar? { didSet { made = nil } }
    var assignedLenient: Bool? { didSet { made = nil } }
    var assignedTwoDigitStartDate: Date? { didSet { made = nil } }
    var assignedGregorianStartDate: Date? { didSet { made = nil } }
    var defaultDate: Date? { didSet { made = nil } }
    var formattingContext: Formatter.Context = .unknown { didSet { made = nil } }
    private var assignedSymbols: [ICUDateFormatter.Symbols: [String]] = [:] { didSet { made = nil } }
    private var assignedDayPeriods: [String?] = [nil, nil] { didSet { made = nil } }
    var generatesCalendarDates = false
    var formatterBehavior = DateFormatter.Behavior.behavior10_4

    /// The same settings, with a format of its own made when it is first used.
    func copy() -> DateFormatterState {
        var copy = self
        copy.made = nil
        return copy
    }

    /// Setting a style forgets an assigned format (Apple's swift-corelibs-foundation,
    /// DateFormatter.swift, `dateStyle` and `timeStyle`).
    mutating func setDateStyle(_ style: DateFormatter.Style) {
        format = nil
        dateStyle = style
    }

    mutating func setTimeStyle(_ style: DateFormatter.Style) {
        format = nil
        timeStyle = style
    }

    mutating func setDateFormat(_ newFormat: String?) {
        format = newFormat
        formatLeftOut = false
    }

    mutating func setRelative(_ relative: Bool) {
        formatLeftOut = relative && format != nil
        doesRelativeDateFormatting = relative
    }

    var dateFormat: String {
        mutating get { format ?? formatter().pattern }
    }

    var locale: Locale { assignedLocale ?? .current }

    /// Unassigned: `NSTimeZone.default` as it is at each read (docs/spec/Foundation/Date.md, A23).
    var timeZone: TimeZone { assignedTimeZone ?? TimeZone._default }

    var calendar: Calendar {
        mutating get {
            if let assignedCalendar { return assignedCalendar }
            return Locale(identifier: formatter().effectiveLocaleIdentifier).calendar
        }
    }

    var isLenient: Bool {
        mutating get { assignedLenient ?? formatter().isLenient }
    }

    /// Unassigned: 1950-01-01T00:00:00Z when the assigned locale's calendar is the Gregorian
    /// one (CFDateFormatter.c, `__CreateCFDateFormatter`), else none.
    var twoDigitStartDate: Date? {
        if let assignedTwoDigitStartDate { return assignedTwoDigitStartDate }
        return ICUDateFormatter.calendarIdentifier(ofLocale: locale.identifier) == "gregorian" ? ICUDateFormatter.twoDigitStart : nil
    }

    var gregorianStartDate: Date? {
        mutating get { assignedGregorianStartDate ?? formatter().gregorianChange }
    }

    mutating func symbols(_ kind: ICUDateFormatter.Symbols) -> [String] {
        assignedSymbols[kind] ?? formatter().symbols(kind)
    }

    mutating func setSymbols(_ kind: ICUDateFormatter.Symbols, _ symbols: [String]?) {
        assignedSymbols[kind] = symbols
    }

    /// AM (0) or PM (1).
    mutating func dayPeriod(_ index: Int) -> String {
        assignedDayPeriods[index] ?? formatter().dayPeriodSymbol(Int32(index))
    }

    mutating func setDayPeriod(_ index: Int, _ symbol: String?) {
        assignedDayPeriods[index] = symbol
    }

    /// The ICU format of the settings.
    mutating func formatter() -> ICUDateFormatter {
        if let made, made.settings.timeZoneIdentifier == timeZone.identifier { return made }
        let settings = ICUDateFormatSettings(
            localeIdentifier: locale.identifier,
            dateStyle: dateStyle.rawValue,
            timeStyle: timeStyle.rawValue,
            timeZoneIdentifier: timeZone.identifier,
            calendarIdentifier: assignedCalendar.map { DateFormatterState.icuName($0.identifier) },
            isLenient: assignedLenient,
            relative: doesRelativeDateFormatting,
            format: format,
            formatLeftOut: formatLeftOut,
            twoDigitStartDate: twoDigitStartDate,
            defaultDate: defaultDate,
            gregorianStartDate: assignedGregorianStartDate,
            context: formattingContext.icuContext,
            symbols: assignedSymbols,
            amSymbol: assignedDayPeriods[0],
            pmSymbol: assignedDayPeriods[1])
        let new = ICUDateFormatter(settings)
        made = new
        return new
    }

    /// The name ICU gives a calendar; a calendar ICU has no data for cannot be formatted yet.
    private static func icuName(_ identifier: Calendar.Identifier) -> String {
        let name = identifier._cfCalendarIdentifier
        if !ICUDateFormatter.knownCalendars.contains(name) {
            nashiUnimplemented("DateFormatter.calendar")
        }
        return name
    }
}
