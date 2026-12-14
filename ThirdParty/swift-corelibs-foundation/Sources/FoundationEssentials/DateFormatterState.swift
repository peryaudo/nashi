// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2002-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// What a DateFormatter keeps: the values assigned to it, nil for a property nobody assigned or
// that was assigned nil, and the ICU format made from them (ICUDateFormatter.swift), made again
// after any change. Adapted from swiftlang/swift-corelibs-foundation, tag swift-6.4.3-RELEASE: the
// type `State`, `copy(with:)`, `localizedString(from:dateStyle:timeStyle:)` and
// `setLocalizedDateFormatFromTemplate(_:)` of `Sources/Foundation/DateFormatter.swift`, and the
// default two-digit start in `__CreateCFDateFormatter` of `Sources/CoreFoundation/CFDateFormatter.c`.
// Changed by Nashi: the assigned symbols are one table; an assigned `isLenient` is told from none,
// and a capitalization context and the behavior are kept; the time zone and the calendar nobody
// assigned come from Foundation's value types; the white space is FoundationEssentials' own set.
// The class itself is Sources/Foundation/ValueTypes/Essentials/DateFormatter.swift.

import _NashiFormatterTypes

struct DateFormatterState {
    private var made: ICUDateFormatter?

    var dateStyle: DateFormatter.Style = .none { didSet { made = nil } }
    var timeStyle: DateFormatter.Style = .none { didSet { made = nil } }
    private(set) var format: String? { didSet { made = nil } }
    var doesRelativeDateFormatting = false { didSet { made = nil } }
    var assignedLocale: Locale? { didSet { made = nil } }
    var assignedTimeZone: TimeZone? { didSet { made = nil } }
    var assignedCalendar: Calendar? { didSet { made = nil } }
    var assignedLenient: Bool? { didSet { made = nil } }
    var assignedTwoDigitStartDate: Date? { didSet { made = nil } }
    var assignedGregorianStartDate: Date? { didSet { made = nil } }
    var defaultDate: Date? { didSet { made = nil } }
    var assignedFormattingContext: Formatter.Context? { didSet { made = nil } }
    var formattingContext: Formatter.Context { assignedFormattingContext ?? .unknown }
    private(set) var assignedSymbols: [ICUDateFormatter.Symbols: [String]] = [:] { didSet { made = nil } }
    private(set) var assignedDayPeriods: [String?] = [nil, nil] { didSet { made = nil } }
    var generatesCalendarDates = false
    var formatterBehavior = DateFormatter.Behavior.behavior10_4

    /// The same settings, with a format of its own made when it is first used.
    func copy() -> DateFormatterState {
        var copy = self
        copy.made = nil
        return copy
    }

    /// Setting a style forgets an assigned format.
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
    /// one, else none.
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
            calendarIdentifier: assignedCalendar.map { $0.identifier.icuName },
            isLenient: assignedLenient,
            relative: doesRelativeDateFormatting,
            format: format,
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

    mutating func string(from date: Date) -> String {
        formatter().string(from: date)
    }

    /// Only white space may follow the date in the text.
    mutating func date(from string: String) -> Date? {
        let text = Array(string.utf16)
        let (date, used) = formatter().parse(text)
        guard let date, DateFormatterState.isWhiteSpace(text[used...]) else { return nil }
        return date
    }

    /// Whether the code units are only white space as `CharacterSet.whitespaces` counts it: this
    /// module's set of CoreFoundation's members, the tab and the space separators with U+200B
    /// (`date_formatted_trailing_whitespace_zwsp` of `Foundation/JSONDecoder`).
    private static func isWhiteSpace(_ units: ArraySlice<UInt16>) -> Bool {
        let whitespace = BuiltInUnicodeScalarSet(type: .whitespace)
        return String(decoding: units, as: UTF16.self).unicodeScalars.allSatisfy { whitespace.contains($0) }
    }
}

/// What the members of DateFormatter of the same meaning do.
extension DateFormatter {
    /// A new formatter with the same settings.
    func copyOfSettings() -> DateFormatter {
        let copy = DateFormatter()
        let settings = held { $0.copy() }
        copy.held { $0 = settings }
        return copy
    }

    /// The text a new formatter of behavior 10.4 with the two styles gives.
    static func text(from date: Date, dateStyle: Style, timeStyle: Style) -> String {
        let formatter = DateFormatter()
        formatter.formatterBehavior = .behavior10_4
        formatter.dateStyle = dateStyle
        formatter.timeStyle = timeStyle
        return formatter.string(from: date)
    }

    /// Takes the pattern the formatter's locale gives for the template, when it gives one.
    func takeDateFormat(fromTemplate template: String) {
        if let format = DateFormatter.dateFormat(fromTemplate: template, options: 0, locale: locale) {
            dateFormat = format
        }
    }
}
