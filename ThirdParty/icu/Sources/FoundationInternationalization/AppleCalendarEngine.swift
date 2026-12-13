// SPDX-License-Identifier: Unicode-3.0
// © 2016 and later: Unicode, Inc. and others.
// License & terms of use: http://www.unicode.org/copyright.html
// Copyright (C) 1997-2016, 2007-2023, International Business Machines Corporation and others.
// All Rights Reserved.
//
// The ICU calendar of the Hindu and Vietnamese identifiers, as the ICU of iOS computes it: the generic
// machinery of ICU's Calendar (fields with their stamps, the resolution of fields to a julian
// day, the time fields, the week fields, add, roll, the field difference and the actual
// limits) with the overrides of the Hindu and Vietnamese calendars, adapted from apple-oss-distributions/ICU at
// the tag ICU-76142.2: `icu/icu4c/source/i18n/calendar.cpp`, `icu/icu4c/source/i18n/hinducal.cpp`
// `icu/icu4c/source/i18n/chnsecal.cpp` and `icu/icu4c/source/i18n/unicode/calendar.h`.
// Changed by Nashi: written in Swift as one
// structure for these calendars; the time zone, the week data of the locale and the weekend,
// which ICU's Calendar asks of its zone and locale data, come from the _CalendarZone of
// Sources/Foundation/Calendar/Internationalization/HinduSupport.swift.

#if canImport(FoundationEssentials)
import FoundationEssentials
#endif

internal import _FoundationICU

#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif

private let fieldCount = 25

private let kUnset = 0
private let kInternallySet = 1
private let kMinimumUserStamp = 2
private let stampMax = 10000
private let kResolveRemap = 32
private let oneDay = 86400000.0
private let oneHour = 3600000.0
private let oneWeek = 7 * 86400000.0
private let epochStartAsJulianDay = 2440588
private let maxMillis = Double(0x7F000000 - 2440588) * 86400000.0
private let minMillis = Double(-0x7F000000 - 2440588) * 86400000.0

private enum F {
    static let era = 0, year = 1, month = 2, weekOfYear = 3, weekOfMonth = 4, dayOfMonth = 5,
               dayOfYear = 6, dayOfWeek = 7, dayOfWeekInMonth = 8, amPm = 9, hour = 10,
               hourOfDay = 11, minute = 12, second = 13, millisecond = 14, zoneOffset = 15,
               dstOffset = 16, yearWOY = 17, dowLocal = 18, extendedYear = 19, julianDay = 20,
               millisecondsInDay = 21, isLeapMonth = 22, ordinalMonth = 23, isRepeatedDay = 24
}

private enum LimitType: Int { case minimum = 0, greatestMinimum, leastMaximum, maximum }

/// ICU's kCalendarLimits, the limits of the fields Calendar itself decides.
private let calendarLimits: [[Int]] = [
    [-1, -1, -1, -1], [-1, -1, -1, -1], [-1, -1, -1, -1], [-1, -1, -1, -1], [-1, -1, -1, -1],
    [-1, -1, -1, -1], [-1, -1, -1, -1], [1, 1, 7, 7], [-1, -1, -1, -1], [0, 0, 1, 1],
    [0, 0, 11, 11], [0, 0, 23, 23], [0, 0, 59, 59], [0, 0, 59, 59], [0, 0, 999, 999],
    [-24 * 3600000, -16 * 3600000, 12 * 3600000, 30 * 3600000], [-1 * 3600000, -1 * 3600000, 2 * 3600000, 2 * 3600000],
    [-1, -1, -1, -1], [1, 1, 7, 7], [-1, -1, -1, -1], [-0x7F000000, -0x7F000000, 0x7F000000, 0x7F000000],
    [0, 0, 24 * 3600000 - 1, 24 * 3600000 - 1], [0, 0, 1, 1], [0, 0, 11, 11], [0, 0, 1, 1],
]

/// hinducal.cpp's LIMITS.
private let hinduLimits: [[Int]] = [
    [0, 0, 0, 0], [-5000000, -5000000, 5000000, 5000000], [0, 0, 11, 11], [1, 1, 52, 53],
    [-1, -1, -1, -1], [1, 1, 29, 30], [1, 1, 353, 385], [-1, -1, -1, -1], [-1, -1, 5, 5],
    [-1, -1, -1, -1], [-1, -1, -1, -1], [-1, -1, -1, -1], [-1, -1, -1, -1], [-1, -1, -1, -1],
    [-1, -1, -1, -1], [-1, -1, -1, -1], [-1, -1, -1, -1], [-5000000, -5000000, 5000000, 5000000],
    [-1, -1, -1, -1], [-5000000, -5000000, 5000000, 5000000], [-1, -1, -1, -1], [-1, -1, -1, -1],
    [0, 0, 1, 1], [0, 0, 11, 11], [0, 0, 1, 1],
]

/// A resolution table: groups of lines; a line's first entry may carry kResolveRemap.
private typealias ResolutionTable = [[[Int]]]

/// HINDU_DATE_PRECEDENCE and CHINESE_DATE_PRECEDENCE are identical.
private let datePrecedence: ResolutionTable = [
    [
        [F.dayOfMonth], [F.weekOfYear, F.dayOfWeek], [F.weekOfMonth, F.dayOfWeek],
        [F.dayOfWeekInMonth, F.dayOfWeek], [F.weekOfYear, F.dowLocal], [F.weekOfMonth, F.dowLocal],
        [F.dayOfWeekInMonth, F.dowLocal], [F.dayOfYear], [kResolveRemap | F.dayOfMonth, F.isLeapMonth],
    ],
    [
        [F.weekOfYear], [F.weekOfMonth], [F.dayOfWeekInMonth],
        [kResolveRemap | F.dayOfWeekInMonth, F.dayOfWeek], [kResolveRemap | F.dayOfWeekInMonth, F.dowLocal],
    ],
]

private let monthPrecedence: ResolutionTable = [[[F.month], [F.ordinalMonth]]]
private let dowPrecedence: ResolutionTable = [[[F.dayOfWeek], [F.dowLocal]]]
private let yearPrecedence: ResolutionTable = [[[F.year], [F.extendedYear], [F.yearWOY, F.weekOfYear]]]

enum _AppleCalendarRules {
    case hindu(_HinduCalendarRules)
    case vietnamese
}

/// A copy of this state is ICU's clone().
struct _AppleICUCalendar {
    private typealias Vietnamese = _VietnameseCalendar
    let rules: _AppleCalendarRules
    private var leapBetweenSolstices = false
    let zone: _CalendarZone

    private var fields = [Int](repeating: 0, count: fieldCount)
    private var stamps = [Int](repeating: kUnset, count: fieldCount)
    private var time = 0.0
    private var isTimeSet = false
    private var areFieldsSet = false
    private var areAllFieldsSet = false
    private var areFieldsVirtuallySet = false
    private var nextStamp = kMinimumUserStamp

    init(rules: _AppleCalendarRules, zone: _CalendarZone) {
        self.rules = rules
        self.zone = zone
    }

    var firstDayOfWeek: Int { zone.attribute(UCAL_FIRST_DAY_OF_WEEK) }
    var minimalDaysInFirstWeek: Int { zone.attribute(UCAL_MINIMAL_DAYS_IN_FIRST_WEEK) }

    // MARK: Fields

    mutating func clear() {
        for i in 0..<fieldCount {
            fields[i] = 0
            stamps[i] = kUnset
        }
        isTimeSet = false
        areFieldsSet = false
        areAllFieldsSet = false
        areFieldsVirtuallySet = false

        // Apple's Calendar::clear seeds the era of Chinese-family calendars from now.
        if case .vietnamese = rules {
            var current = self
            var status = U_ZERO_ERROR
            current.setTimeInMillis(Date.now.timeIntervalSince1970 * 1000, &status)
            let era = current.get(F.era, &status)
            if status.isSuccess {
                set(F.era, era)
            }
        }
    }

    mutating func clear(_ field: Int) {
        if areFieldsVirtuallySet {
            var ignored = U_ZERO_ERROR
            computeFields(&ignored)
        }
        fields[field] = 0
        stamps[field] = kUnset
        if field == F.month {
            fields[F.ordinalMonth] = 0
            stamps[F.ordinalMonth] = kUnset
        }
        if field == F.ordinalMonth {
            fields[F.month] = 0
            stamps[F.month] = kUnset
        }
        isTimeSet = false
        areFieldsSet = false
        areAllFieldsSet = false
        areFieldsVirtuallySet = false
    }

    private func isSet(_ field: Int) -> Bool {
        areFieldsVirtuallySet || stamps[field] != kUnset
    }

    mutating func set(_ field: Int, _ value: Int) {
        if areFieldsVirtuallySet {
            var ignored = U_ZERO_ERROR
            computeFields(&ignored)
        }
        fields[field] = Int(Int32(truncatingIfNeeded: value))
        if nextStamp == stampMax {
            recalculateStamp()
        }
        stamps[field] = nextStamp
        nextStamp += 1
        isTimeSet = false
        areFieldsSet = false
        areFieldsVirtuallySet = false
    }

    private mutating func recalculateStamp() {
        nextStamp = 1
        for _ in 0..<fieldCount {
            var currentValue = stampMax
            var index = -1
            for i in 0..<fieldCount where stamps[i] > nextStamp && stamps[i] < currentValue {
                currentValue = stamps[i]
                index = i
            }
            if index >= 0 {
                nextStamp += 1
                stamps[index] = nextStamp
            } else {
                break
            }
        }
        nextStamp += 1
    }

    mutating func get(_ field: Int, _ status: inout UErrorCode) -> Int {
        guard status.isSuccess else { return 0 }
        complete(&status)
        return status.isSuccess ? fields[field] : 0
    }

    private mutating func internalSet(_ field: Int, _ value: Int) {
        fields[field] = value
        stamps[field] = kInternallySet
    }

    private func internalGet(_ field: Int) -> Int { fields[field] }

    private func internalGet(_ field: Int, _ defaultValue: Int) -> Int {
        stamps[field] > kUnset ? fields[field] : defaultValue
    }

    private func newestStamp(_ first: Int, _ last: Int, _ bestStampSoFar: Int) -> Int {
        var best = bestStampSoFar
        for i in first...last where stamps[i] > best {
            best = stamps[i]
        }
        return best
    }

    private func newerField(_ defaultField: Int, _ alternateField: Int) -> Int {
        stamps[alternateField] > stamps[defaultField] ? alternateField : defaultField
    }

    private mutating func internalGetMonth(_ status: inout UErrorCode) -> Int {
        if resolveFields(monthPrecedence) == F.month { return internalGet(F.month, 0) }
        let ordinal = internalGet(F.ordinalMonth)
        guard case .vietnamese = rules else { return ordinal }
        var work = self
        work.set(F.month, 0)
        work.set(F.isLeapMonth, 0)
        work.set(F.dayOfMonth, 1)
        work.roll(F.month, ordinal, &status)
        internalSet(F.isLeapMonth, work.get(F.isLeapMonth, &status))
        let month = work.get(F.month, &status)
        internalSet(F.month, month)
        return month
    }

    // MARK: Time

    mutating func setTimeInMillis(_ millis: Double, _ status: inout UErrorCode) {
        guard status.isSuccess else { return }
        var millis = millis
        if millis > maxMillis {
            millis = maxMillis
        } else if millis < minMillis {
            millis = minMillis
        } else if millis.isNaN {
            status = U_ILLEGAL_ARGUMENT_ERROR
            return
        }
        time = millis
        areFieldsSet = false
        areAllFieldsSet = false
        isTimeSet = true
        areFieldsVirtuallySet = true
        for i in 0..<fieldCount {
            fields[i] = 0
            stamps[i] = kUnset
        }
    }

    mutating func getTimeInMillis(_ status: inout UErrorCode) -> Double {
        guard status.isSuccess else { return 0 }
        if !isTimeSet {
            updateTime(&status)
        }
        return status.isSuccess ? time : 0
    }

    private mutating func complete(_ status: inout UErrorCode) {
        guard status.isSuccess else { return }
        if !isTimeSet {
            updateTime(&status)
            guard status.isSuccess else { return }
        }
        if !areFieldsSet {
            computeFields(&status)
            guard status.isSuccess else { return }
            areFieldsSet = true
            areAllFieldsSet = true
        }
    }

    private mutating func updateTime(_ status: inout UErrorCode) {
        computeTime(&status)
        guard status.isSuccess else { return }
        areFieldsSet = false
        isTimeSet = true
        areFieldsVirtuallySet = false
    }

    // MARK: Time to fields

    private static func julianDayToDayOfWeek(_ julian: Int) -> Int {
        let dayOfWeek = (julian + 1) % 7
        return dayOfWeek + (dayOfWeek < 0 ? 7 + 1 : 1)
    }

    private mutating func computeFields(_ status: inout UErrorCode) {
        guard status.isSuccess else { return }
        var localMillis = time
        let (raw, dst) = zone.offsets(at: localMillis, &status)
        guard status.isSuccess else { return }
        localMillis += Double(raw + dst)

        // ERA, YEAR, MONTH, DAY_OF_MONTH, DAY_OF_YEAR, EXTENDED_YEAR, ORDINAL_MONTH are left
        // unset for the subclass; every other field is marked as set internally.
        let computedBySubclass: Set<Int> = [F.era, F.year, F.month, F.dayOfMonth, F.dayOfYear, F.extendedYear, F.ordinalMonth]
        for i in 0..<fieldCount {
            stamps[i] = computedBySubclass.contains(i) ? kUnset : kInternallySet
        }

        let days = floor(localMillis / oneDay)
        let millisInDay = Int(floor(localMillis) - days * oneDay)
        let julianDays = days + Double(epochStartAsJulianDay)
        guard julianDays <= Double(Int32.max) && julianDays >= Double(Int32.min) else {
            status = U_ILLEGAL_ARGUMENT_ERROR
            return
        }
        internalSet(F.julianDay, Int(julianDays))
        let dow = Self.julianDayToDayOfWeek(fields[F.julianDay])
        internalSet(F.dayOfWeek, dow)
        var dowLocal = dow - firstDayOfWeek + 1
        if dowLocal < 1 {
            dowLocal += 7
        }
        internalSet(F.dowLocal, dowLocal)
        fields[F.dowLocal] = dowLocal

        handleComputeFields(fields[F.julianDay], &status)
        computeWeekFields()

        var inDay = millisInDay
        fields[F.millisecondsInDay] = inDay
        fields[F.millisecond] = inDay % 1000
        inDay /= 1000
        fields[F.second] = inDay % 60
        inDay /= 60
        fields[F.minute] = inDay % 60
        inDay /= 60
        fields[F.hourOfDay] = inDay
        fields[F.amPm] = inDay / 12
        fields[F.hour] = inDay % 12
        fields[F.zoneOffset] = raw
        fields[F.dstOffset] = dst
    }

    private mutating func computeWeekFields() {
        let eyear = fields[F.extendedYear]
        let dayOfWeek = fields[F.dayOfWeek]
        let dayOfYear = fields[F.dayOfYear]
        let firstDay = firstDayOfWeek
        let minimalDays = minimalDaysInFirstWeek
        var yearOfWeekOfYear = eyear
        let relDow = (dayOfWeek + 7 - firstDay) % 7
        let relDowJan1 = (dayOfWeek - dayOfYear + 7001 - firstDay) % 7
        var woy = (dayOfYear - 1 + relDowJan1) / 7
        if (7 - relDowJan1) >= minimalDays {
            woy += 1
        }
        if woy == 0 {
            let prevDoy = dayOfYear + handleGetYearLength(eyear - 1)
            woy = weekNumber(prevDoy, prevDoy, dayOfWeek)
            yearOfWeekOfYear -= 1
        } else {
            let lastDoy = handleGetYearLength(eyear)
            if dayOfYear >= (lastDoy - 5) {
                var lastRelDow = (relDow + lastDoy - dayOfYear) % 7
                if lastRelDow < 0 {
                    lastRelDow += 7
                }
                if (6 - lastRelDow) >= minimalDays && (dayOfYear + 7 - relDow) > lastDoy {
                    woy = 1
                    yearOfWeekOfYear += 1
                }
            }
        }
        fields[F.weekOfYear] = woy
        fields[F.yearWOY] = yearOfWeekOfYear
        let dayOfMonth = fields[F.dayOfMonth]
        fields[F.weekOfMonth] = weekNumber(dayOfMonth, dayOfMonth, dayOfWeek)
        fields[F.dayOfWeekInMonth] = (dayOfMonth - 1) / 7 + 1
    }

    private func weekNumber(_ desiredDay: Int, _ dayOfPeriod: Int, _ dayOfWeek: Int) -> Int {
        var periodStartDayOfWeek = (dayOfWeek - firstDayOfWeek - dayOfPeriod + 1) % 7
        if periodStartDayOfWeek < 0 {
            periodStartDayOfWeek += 7
        }
        var weekNo = (desiredDay + periodStartDayOfWeek - 1) / 7
        if (7 - periodStartDayOfWeek) >= minimalDaysInFirstWeek {
            weekNo += 1
        }
        return weekNo
    }

    private mutating func handleComputeFields(_ julianDay: Int, _ status: inout UErrorCode) {
        switch rules {
        case .vietnamese:
            let day = julianDay - epochStartAsJulianDay
            guard Self.fitsInt32(day) else {
                status = U_ILLEGAL_ARGUMENT_ERROR
                return
            }
            let date = Vietnamese.fields(day)
            leapBetweenSolstices = date.leapBetweenSolstices
            internalSet(F.era, date.cycle)
            internalSet(F.year, date.year)
            internalSet(F.extendedYear, date.extendedYear)
            internalSet(F.month, date.month)
            internalSet(F.ordinalMonth, date.ordinalMonth)
            internalSet(F.isLeapMonth, date.leapMonth ? 1 : 0)
            internalSet(F.dayOfMonth, date.day)
            internalSet(F.dayOfYear, date.dayOfYear)
        case .hindu(let rules) where rules.kind == .solar:
            let date = rules.solarFromFixed(julianDay)
            internalSet(F.year, date.year)
            internalSet(F.extendedYear, date.year)
            internalSet(F.month, date.month)
            internalSet(F.ordinalMonth, date.month)
            internalSet(F.dayOfMonth, date.day)
            internalSet(F.dayOfYear, julianDay - handleComputeMonthStart(date.year, 0, false, &status))
        case .hindu(let rules):
            let date = rules.lunarFromFixed(julianDay)
            internalSet(F.year, date.year)
            internalSet(F.month, date.month)
            internalSet(F.isLeapMonth, date.leapMonth ? 1 : 0)
            internalSet(F.dayOfMonth, date.day)
            internalSet(F.isRepeatedDay, date.leapDay ? 1 : 0)
            internalSet(F.dayOfYear, julianDay - handleComputeMonthStart(date.year, -rules.monthOffset, false, &status))
        }
    }

    // MARK: Fields to time

    private mutating func computeTime(_ status: inout UErrorCode) {
        guard status.isSuccess else { return }
        let julianDay = computeJulianDay(&status)
        guard status.isSuccess else { return }
        let millis = (Double(julianDay) - Double(epochStartAsJulianDay)) * oneDay
        let millisInDay: Double
        if stamps[F.millisecondsInDay] >= kMinimumUserStamp && newestStamp(F.amPm, F.millisecond, kUnset) <= stamps[F.millisecondsInDay] {
            millisInDay = Double(internalGet(F.millisecondsInDay))
        } else {
            millisInDay = computeMillisInDay()
        }
        let t: Double
        if stamps[F.zoneOffset] >= kMinimumUserStamp || stamps[F.dstOffset] >= kMinimumUserStamp {
            t = millis + millisInDay - Double(internalGet(F.zoneOffset)) - Double(internalGet(F.dstOffset))
        } else {
            t = zone.instant(julianDay: julianDay, millisInDay: millisInDay, &status)
        }
        if status.isSuccess {
            time = t
        }
    }

    private func computeMillisInDay() -> Double {
        var millisInDay = 0.0
        let hourOfDayStamp = stamps[F.hourOfDay]
        let hourStamp = max(stamps[F.hour], stamps[F.amPm])
        let bestStamp = max(hourStamp, hourOfDayStamp)
        if bestStamp != kUnset {
            if bestStamp == hourOfDayStamp {
                millisInDay += Double(internalGet(F.hourOfDay))
            } else {
                millisInDay += Double(internalGet(F.hour))
                millisInDay += internalGet(F.amPm) % 2 == 0 ? 0 : 12
            }
        }
        millisInDay *= 60
        millisInDay += Double(internalGet(F.minute))
        millisInDay *= 60
        millisInDay += Double(internalGet(F.second))
        millisInDay *= 1000
        millisInDay += Double(internalGet(F.millisecond))
        return millisInDay
    }

    private mutating func computeJulianDay(_ status: inout UErrorCode) -> Int {
        if stamps[F.julianDay] >= kMinimumUserStamp {
            var bestStamp = newestStamp(F.era, F.dayOfWeekInMonth, kUnset)
            bestStamp = newestStamp(F.yearWOY, F.extendedYear, bestStamp)
            bestStamp = newestStamp(F.ordinalMonth, F.ordinalMonth, bestStamp)
            if bestStamp <= stamps[F.julianDay] {
                return internalGet(F.julianDay)
            }
        }
        var bestField = resolveFields(datePrecedence)
        if bestField == fieldCount {
            bestField = F.dayOfMonth
        }
        return handleComputeJulianDay(bestField, &status)
    }

    private func resolveFields(_ table: ResolutionTable) -> Int {
        // The adjustment ICU of iOS makes when DAY_OF_WEEK was set just after MONTH and DATE.
        var stamps = self.stamps
        if stamps[F.dayOfWeek] >= kMinimumUserStamp && stamps[F.dayOfMonth] >= kMinimumUserStamp && stamps[F.month] >= kMinimumUserStamp
            && stamps[F.weekOfYear] == kInternallySet && stamps[F.weekOfMonth] == kInternallySet && stamps[F.dayOfWeekInMonth] == kInternallySet {
            let monthStampDelta = stamps[F.dayOfWeek] - stamps[F.month]
            let dateStampDelta = stamps[F.dayOfWeek] - stamps[F.dayOfMonth]
            if monthStampDelta >= 1 && monthStampDelta <= 3 && dateStampDelta >= 1 && dateStampDelta <= 3 {
                stamps[F.weekOfYear] = kUnset
                stamps[F.weekOfMonth] = kUnset
                stamps[F.dayOfWeekInMonth] = kUnset
            }
        }
        var bestField = fieldCount
        for group in table where bestField == fieldCount {
            var bestStamp = kUnset
            lines: for line in group {
                var lineStamp = kUnset
                for i in (line[0] >= kResolveRemap ? 1 : 0)..<line.count {
                    let s = stamps[line[i]]
                    if s == kUnset {
                        continue lines
                    } else if s > lineStamp {
                        lineStamp = s
                    }
                }
                if lineStamp > bestStamp {
                    var tempBestField = line[0]
                    if tempBestField >= kResolveRemap {
                        tempBestField &= kResolveRemap - 1
                        if tempBestField != F.dayOfMonth || stamps[F.weekOfMonth] < stamps[tempBestField] {
                            bestField = tempBestField
                        }
                    } else {
                        bestField = tempBestField
                    }
                    if bestField == tempBestField {
                        bestStamp = lineStamp
                    }
                }
            }
        }
        return bestField
    }

    private func getLocalDOW() -> Int {
        var dowLocal = 0
        switch resolveFields(dowPrecedence) {
        case F.dayOfWeek: dowLocal = internalGet(F.dayOfWeek) - firstDayOfWeek
        case F.dowLocal: dowLocal = internalGet(F.dowLocal) - 1
        default: break
        }
        dowLocal %= 7
        if dowLocal < 0 {
            dowLocal += 7
        }
        return dowLocal
    }

    private static func fitsInt32(_ value: Int) -> Bool { value >= Int(Int32.min) && value <= Int(Int32.max) }

    private mutating func handleComputeJulianDay(_ bestField: Int, _ status: inout UErrorCode) -> Int {
        let useMonth = bestField == F.dayOfMonth || bestField == F.weekOfMonth || bestField == F.dayOfWeekInMonth
        let year: Int
        if bestField == F.weekOfYear && newerField(F.yearWOY, F.year) == F.yearWOY {
            year = internalGet(F.yearWOY)
        } else {
            year = handleGetExtendedYear(&status)
            guard status.isSuccess else { return 0 }
        }
        internalSet(F.extendedYear, year)
        if year > Int(Int32.max) / 2 {
            status = U_ILLEGAL_ARGUMENT_ERROR
            return 0
        }
        let month = isSet(F.month) || isSet(F.ordinalMonth) ? internalGetMonth(&status) : 0
        var julianDay = handleComputeMonthStart(year, useMonth ? month : 0, useMonth, &status)
        guard status.isSuccess else { return 0 }

        if bestField == F.dayOfMonth {
            let dayOfMonth = isSet(F.dayOfMonth) ? handleComputeOrdinalDay(julianDay) : 1
            guard Self.fitsInt32(dayOfMonth + julianDay) else {
                status = U_ILLEGAL_ARGUMENT_ERROR
                return 0
            }
            return dayOfMonth + julianDay
        }
        if bestField == F.dayOfYear {
            let result = internalGet(F.dayOfYear) + julianDay
            guard Self.fitsInt32(result) else {
                status = U_ILLEGAL_ARGUMENT_ERROR
                return 0
            }
            return result
        }

        let firstDay = firstDayOfWeek
        var first = Self.julianDayToDayOfWeek(julianDay + 1) - firstDay
        if first < 0 {
            first += 7
        }
        let dowLocal = getLocalDOW()
        var date = 1 - first + dowLocal

        if bestField == F.dayOfWeekInMonth {
            if date < 1 {
                date += 7
            }
            let dim = internalGet(F.dayOfWeekInMonth, 1)
            if dim >= 0 {
                date += 7 * (dim - 1)
            } else {
                let m = internalGetMonth(&status)
                let monthLength = handleGetMonthLength(year, m, &status)
                date += ((monthLength - date) / 7 + dim + 1) * 7
            }
        } else {
            if bestField == F.weekOfYear {
                if !isSet(F.yearWOY) || (resolveFields(yearPrecedence) != F.yearWOY && stamps[F.yearWOY] != kInternallySet) {
                    let woy = internalGet(bestField)
                    let nextJulianDay = handleComputeMonthStart(year + 1, 0, false, &status)
                    var nextFirst = Self.julianDayToDayOfWeek(nextJulianDay + 1) - firstDay
                    if nextFirst < 0 {
                        nextFirst += 7
                    }
                    if woy == 1 {
                        if nextFirst > 0 && (7 - nextFirst) >= minimalDaysInFirstWeek {
                            julianDay = nextJulianDay
                            first = Self.julianDayToDayOfWeek(julianDay + 1) - firstDay
                            if first < 0 {
                                first += 7
                            }
                            date = 1 - first + dowLocal
                        }
                    } else if woy >= getLeastMaximum(bestField) {
                        var testDate = date
                        if (7 - first) < minimalDaysInFirstWeek {
                            testDate += 7
                        }
                        testDate += (woy - 1) * 7
                        if julianDay + testDate > nextJulianDay {
                            julianDay = handleComputeMonthStart(year - 1, 0, false, &status)
                            first = Self.julianDayToDayOfWeek(julianDay + 1) - firstDay
                            if first < 0 {
                                first += 7
                            }
                            date = 1 - first + dowLocal
                        }
                    }
                }
            }
            if (7 - first) < minimalDaysInFirstWeek {
                date += 7
            }
            date += 7 * (internalGet(bestField) - 1)
        }
        guard Self.fitsInt32(julianDay + date) else {
            status = U_ILLEGAL_ARGUMENT_ERROR
            return 0
        }
        return julianDay + date
    }

    // MARK: Calendar-specific field and limit rules

    private func handleGetExtendedYear(_ status: inout UErrorCode) -> Int {
        guard case .vietnamese = rules else { return internalGet(F.year, 1) }
        if newestStamp(F.era, F.year, kUnset) <= stamps[F.extendedYear] {
            return internalGet(F.extendedYear, 1)
        }
        let cycle = (internalGet(F.era, 1) - 1) * 60
        let year = cycle + internalGet(F.year, 1)
        guard Self.fitsInt32(cycle), Self.fitsInt32(year) else {
            status = U_ILLEGAL_ARGUMENT_ERROR
            return 0
        }
        return year
    }

    private func handleComputeMonthStart(_ extendedYear: Int, _ month: Int, _ useMonth: Bool, _ status: inout UErrorCode) -> Int {
        switch rules {
        case .vietnamese:
            let leap = useMonth && internalGet(F.isLeapMonth) != 0
            guard let start = Vietnamese.monthStart(extendedYear, month, leap: leap),
                  Self.fitsInt32(start + epochStartAsJulianDay - 1) else {
                status = U_ILLEGAL_ARGUMENT_ERROR
                return 0
            }
            return start + epochStartAsJulianDay - 1
        case .hindu(let rules):
            return rules.kind == .solar ? rules.solarMonthStart(extendedYear, month, useMonth)
                : rules.lunarMonthStart(extendedYear, month, useMonth)
        }
    }

    private func handleGetMonthLength(_ extendedYear: Int, _ month: Int, _ status: inout UErrorCode) -> Int {
        switch rules {
        case .vietnamese:
            let start = handleComputeMonthStart(extendedYear, month, true, &status) - epochStartAsJulianDay + 1
            guard status.isSuccess else { return 0 }
            return Vietnamese.nextMoon(start) - start
        case .hindu(let rules) where rules.kind == .solar:
            return handleComputeMonthStart(extendedYear, month + 1, true, &status)
                - handleComputeMonthStart(extendedYear, month, true, &status)
        case .hindu(let rules):
            return rules.lunarMonthLength(extendedYear, month)
        }
    }

    private func handleGetYearLength(_ extendedYear: Int) -> Int {
        var status = U_ZERO_ERROR
        return handleComputeMonthStart(extendedYear + 1, 0, false, &status)
            - handleComputeMonthStart(extendedYear, 0, false, &status)
    }

    private func handleGetLimit(_ field: Int, _ limitType: LimitType) -> Int {
        switch rules {
        case .vietnamese:
            // Entries where chnsecal.cpp's LIMITS differs from hinducal.cpp.
            switch field {
            case F.era: return [1, 1, 83333, 83333][limitType.rawValue]
            case F.year: return [1, 1, 60, 60][limitType.rawValue]
            case F.weekOfYear: return [1, 1, 50, 55][limitType.rawValue]
            case F.ordinalMonth: return [0, 0, 11, 12][limitType.rawValue]
            case F.isRepeatedDay: return -1
            default: break
            }
        case .hindu(let rules) where rules.kind == .solar:
            if field == F.dayOfMonth && limitType == .leastMaximum { return 29 }
            if field == F.dayOfMonth && limitType == .maximum { return 32 }
            if field == F.dayOfYear && limitType == .leastMaximum { return 365 }
            if field == F.dayOfYear && limitType == .maximum { return 366 }
            if field == F.isLeapMonth || field == F.isRepeatedDay { return -1 }
        case .hindu: break
        }
        return hinduLimits[field][limitType.rawValue]
    }

    /// handleComputeOrdinalDay of the lunisolar calendars: the day of the month that the
    /// fields name, counted from the month start, through skipped and repeated days.
    private func handleComputeOrdinalDay(_ monthStart: Int) -> Int {
        guard case .hindu(let rules) = rules, rules.kind != .solar else {
            return internalGet(F.dayOfMonth, 1)
        }
        let dom = internalGet(F.dayOfMonth, 0)
        let month = internalGet(F.month, 0)
        if dom < 0 || dom > 30 || month < 0 || month > 11 {
            return dom
        }
        let leapMonth = internalGet(F.isLeapMonth, 0) != 0
        let year = internalGet(F.year, 0)
        let rd = internalGet(F.isRepeatedDay, 0)
        var jd = monthStart + dom
        var rdOffset = 0
        var leapMonthOffset = 0
        var date = rules.lunarFromFixed(jd)
        if dom < 0 || month < 0 || year < 0 {
            return dom
        }
        while leapMonth != date.leapMonth {
            jd += 1
            date = rules.lunarFromFixed(jd)
            leapMonthOffset += 1
        }
        let dateRepeated = date.leapDay ? 1 : 0
        if year == date.year && month == date.month && dom == date.day {
            if rd == dateRepeated {
                return leapMonthOffset + dom
            }
            if rd == 1 && dateRepeated == 0 {
                let next = rules.lunarFromFixed(jd + 1)
                return dom == next.day && next.leapDay ? dom + 1 : dom
            } else {
                let previous = rules.lunarFromFixed(jd - 1)
                return dom == previous.day && !previous.leapDay ? dom - 1 : dom
            }
        } else if date.day > dom {
            while date.year < year {
                jd += 1
                date = rules.lunarFromFixed(jd)
            }
            if date.month == month {
                while date.day > dom {
                    jd -= 1
                    date = rules.lunarFromFixed(jd)
                }
            } else if date.month < month {
                while date.month < month {
                    jd += 1
                    date = rules.lunarFromFixed(jd)
                }
                while leapMonth != date.leapMonth {
                    jd += 1
                    date = rules.lunarFromFixed(jd)
                    leapMonthOffset += 1
                }
                while date.day < dom {
                    jd += 1
                    date = rules.lunarFromFixed(jd)
                }
            } else {
                while date.day < dom {
                    jd += 1
                    date = rules.lunarFromFixed(jd)
                }
                while date.day > dom {
                    jd -= 1
                    date = rules.lunarFromFixed(jd)
                }
            }
        } else if date.day < dom {
            while date.year > year {
                jd -= 1
                date = rules.lunarFromFixed(jd)
            }
            if date.month == month {
                while date.day < dom {
                    jd += 1
                    date = rules.lunarFromFixed(jd)
                }
                if rd == 1 && !date.leapDay {
                    let next = rules.lunarFromFixed(jd + 1)
                    rdOffset = dom == next.day && next.leapDay ? 1 : 0
                }
            } else if date.month > month {
                while date.month > month {
                    jd -= 1
                    date = rules.lunarFromFixed(jd)
                }
                while date.day > dom {
                    jd -= 1
                    date = rules.lunarFromFixed(jd)
                }
            } else {
                while date.day < dom {
                    jd += 1
                    date = rules.lunarFromFixed(jd)
                }
                while date.day > dom {
                    jd -= 1
                    date = rules.lunarFromFixed(jd)
                }
            }
        }
        return jd - monthStart + rdOffset
    }

    // MARK: Limits

    private func getLimit(_ field: Int, _ limitType: LimitType) -> Int {
        switch field {
        case F.dayOfWeek, F.amPm, F.hour, F.hourOfDay, F.minute, F.second, F.millisecond, F.zoneOffset,
             F.dstOffset, F.dowLocal, F.julianDay, F.millisecondsInDay:
            return calendarLimits[field][limitType.rawValue]
        case F.weekOfMonth:
            switch limitType {
            case .minimum:
                return minimalDaysInFirstWeek == 1 ? 1 : 0
            case .greatestMinimum:
                return 1
            case .leastMaximum:
                return (handleGetLimit(F.dayOfMonth, limitType) + (7 - minimalDaysInFirstWeek)) / 7
            case .maximum:
                return (handleGetLimit(F.dayOfMonth, limitType) + 6 + (7 - minimalDaysInFirstWeek)) / 7
            }
        default:
            return handleGetLimit(field, limitType)
        }
    }

    private func getMinimum(_ field: Int) -> Int { getLimit(field, .minimum) }
    private func getMaximum(_ field: Int) -> Int { getLimit(field, .maximum) }
    private func getGreatestMinimum(_ field: Int) -> Int { getLimit(field, .greatestMinimum) }
    private func getLeastMaximum(_ field: Int) -> Int { getLimit(field, .leastMaximum) }

    /// ucal_getLimit.
    mutating func limit(_ field: Int, _ type: UCalendarLimitType, _ status: inout UErrorCode) -> Int {
        switch type {
        case UCAL_MINIMUM: return getMinimum(field)
        case UCAL_MAXIMUM: return getMaximum(field)
        case UCAL_GREATEST_MINIMUM: return getGreatestMinimum(field)
        case UCAL_LEAST_MAXIMUM: return getLeastMaximum(field)
        case UCAL_ACTUAL_MINIMUM: return getActualMinimum(field, &status)
        case UCAL_ACTUAL_MAXIMUM: return getActualMaximum(field, &status)
        default: return -1
        }
    }

    private func getActualMinimum(_ field: Int, _ status: inout UErrorCode) -> Int {
        guard status.isSuccess else { return 0 }
        var fieldValue = getGreatestMinimum(field)
        let endValue = getMinimum(field)
        if fieldValue == endValue {
            return fieldValue
        }
        var work = self
        var result = fieldValue
        repeat {
            work.set(field, fieldValue)
            if work.get(field, &status) != fieldValue {
                break
            }
            result = fieldValue
            fieldValue -= 1
        } while fieldValue >= endValue
        return status.isSuccess ? result : 0
    }

    private func getActualMaximum(_ field: Int, _ status: inout UErrorCode) -> Int {
        guard status.isSuccess else { return 0 }
        switch field {
        case F.dayOfMonth:
            var work = self
            work.prepareGetActual(field, false, &status)
            let eyear = work.get(F.extendedYear, &status)
            let month = work.get(F.month, &status)
            return handleGetMonthLength(eyear, month, &status)
        case F.dayOfYear:
            var work = self
            work.prepareGetActual(field, false, &status)
            return handleGetYearLength(work.get(F.extendedYear, &status))
        case F.dayOfWeek, F.amPm, F.hour, F.hourOfDay, F.minute, F.second, F.millisecond, F.zoneOffset,
             F.dstOffset, F.dowLocal, F.julianDay, F.millisecondsInDay:
            return getMaximum(field)
        case F.ordinalMonth:
            let days = getActualMaximum(F.dayOfYear, &status)
            if case .vietnamese = rules { return days > 360 ? getMaximum(field) : getLeastMaximum(field) }
            return days == 366 ? getMaximum(field) : getLeastMaximum(field)
        default:
            return getActualHelper(field, getLeastMaximum(field), getMaximum(field), &status)
        }
    }

    private mutating func prepareGetActual(_ field: Int, _ isMinimum: Bool, _ status: inout UErrorCode) {
        guard status.isSuccess else { return }
        set(F.millisecondsInDay, 0)
        switch field {
        case F.year, F.extendedYear:
            set(F.dayOfYear, getGreatestMinimum(F.dayOfYear))
        case F.yearWOY:
            set(F.weekOfYear, getGreatestMinimum(F.weekOfYear))
            set(F.dayOfMonth, getGreatestMinimum(F.dayOfMonth))
        case F.month:
            set(F.dayOfMonth, getGreatestMinimum(F.dayOfMonth))
        case F.dayOfWeekInMonth:
            set(F.dayOfMonth, 1)
            set(F.dayOfWeek, get(F.dayOfWeek, &status))
        case F.weekOfMonth, F.weekOfYear:
            var dow = firstDayOfWeek
            if isMinimum {
                dow = (dow + 6) % 7
                if dow < 1 {
                    dow += 7
                }
            }
            set(F.dayOfWeek, dow)
        default:
            break
        }
        set(field, getGreatestMinimum(field))
    }

    private func getActualHelper(_ field: Int, _ startValue: Int, _ endValue: Int, _ status: inout UErrorCode) -> Int {
        guard status.isSuccess else { return 0 }
        if startValue == endValue {
            return startValue
        }
        let delta = endValue > startValue ? 1 : -1
        var work = self
        work.complete(&status)
        work.prepareGetActual(field, delta < 0, &status)
        work.set(field, startValue)
        var startValue = startValue
        var result = startValue
        if (work.get(field, &status) != startValue && field != F.weekOfMonth && delta > 0) || !status.isSuccess {
            // The start value is out of range: it is the answer.
        } else {
            repeat {
                startValue += delta
                work.add(field, delta, &status)
                if work.get(field, &status) != startValue || !status.isSuccess {
                    break
                }
                result = startValue
            } while startValue != endValue
        }
        return result
    }

    private mutating func pinField(_ field: Int, _ status: inout UErrorCode) {
        guard status.isSuccess else { return }
        let max = getActualMaximum(field, &status)
        let min = getActualMinimum(field, &status)
        if fields[field] > max {
            set(field, max)
        } else if fields[field] < min {
            set(field, min)
        }
    }

    // MARK: add, roll, fieldDifference

    mutating func add(_ field: Int, _ amount: Int, _ status: inout UErrorCode) {
        guard status.isSuccess else { return }
        if field == F.month || field == F.ordinalMonth {
            switch rules {
            case .vietnamese: return offsetMonth(amount, wrapping: false, &status)
            case .hindu(let rules) where rules.kind != .solar: return addMonths(amount, rules, &status)
            case .hindu: break
            }
        }
        calendarAdd(field, amount, &status)
    }

    /// ChineseCalendar::offsetMonth, shared by add and roll.
    private mutating func offsetMonth(_ amount: Int, wrapping: Bool, _ status: inout UErrorCode) {
        guard amount != 0 else { return }
        let dom = get(F.dayOfMonth, &status)
        let start = get(F.julianDay, &status) - epochStartAsJulianDay - dom + 1
        guard status.isSuccess else { return }
        var delta = amount
        if wrapping {
            guard let rolled = Vietnamese.rollDelta(amount, start: start, month: fields[F.month],
                    leap: fields[F.isLeapMonth] == 1, extra: leapBetweenSolstices) else {
                status = U_ILLEGAL_ARGUMENT_ERROR
                return
            }
            guard rolled != 0 else { return }
            delta = rolled
        }
        guard let target = Vietnamese.offsetMonth(start, by: delta) else {
            status = U_ILLEGAL_ARGUMENT_ERROR
            return
        }
        let jd = target + epochStartAsJulianDay - 1 + dom
        if dom > 29 {
            set(F.julianDay, jd - 1)
            complete(&status)
            guard status.isSuccess, getActualMaximum(F.dayOfMonth, &status) >= dom else { return }
        }
        set(F.julianDay, jd)
    }

    /// HinduLunarCalendar::add for MONTH and ORDINAL_MONTH.
    private mutating func addMonths(_ amount: Int, _ rules: _HinduCalendarRules, _ status: inout UErrorCode) {
        guard amount != 0 else { return }
        typealias A = _HinduAstronomy
        let year = get(F.year, &status)
        let month = get(F.month, &status)
        let tableStart = rules.kind == .amanta || year < A.monthStartTableLow || year + (month + amount) / 12 > A.monthStartTableHigh
            ? nil : A.monthStart(year: year, month: month + amount)
        if let targetMonthStart = tableStart, let nextMonthStart = A.monthStart(year: year, month: month + amount + 1) {
            var dom = get(F.dayOfMonth, &status)
            let targetMonthLength = nextMonthStart - targetMonthStart
            if dom > targetMonthLength {
                dom = targetMonthLength
            }
            set(F.julianDay, targetMonthStart + dom)
            complete(&status)
        } else {
            let day = _hinduInt32(Double(get(F.julianDay, &status)) + Double(amount) * A.synodicMonth)
            guard status.isSuccess else { return }
            handleComputeFields(day, &status)
            set(F.julianDay, day)
            complete(&status)
        }
    }

    private mutating func calendarAdd(_ field: Int, _ amount: Int, _ status: inout UErrorCode) {
        guard amount != 0 else { return }
        var delta = Double(amount)
        var keepWallTimeInvariant = true
        switch field {
        case F.era:
            let era = get(F.era, &status)
            guard status.isSuccess else { return }
            guard Self.fitsInt32(era + amount) else {
                status = U_ILLEGAL_ARGUMENT_ERROR
                return
            }
            set(F.era, era + amount)
            pinField(F.era, &status)
            return
        case F.year, F.yearWOY, F.extendedYear, F.month, F.ordinalMonth:
            let value = get(field, &status)
            guard status.isSuccess else { return }
            guard Self.fitsInt32(value + amount) else {
                status = U_ILLEGAL_ARGUMENT_ERROR
                return
            }
            set(field, value + amount)
            pinField(F.dayOfMonth, &status)
            return
        case F.weekOfYear, F.weekOfMonth, F.dayOfWeekInMonth:
            delta *= oneWeek
        case F.amPm:
            delta *= 12 * oneHour
        case F.dayOfMonth, F.dayOfYear, F.dayOfWeek, F.dowLocal, F.julianDay:
            delta *= oneDay
        case F.hourOfDay, F.hour:
            delta *= oneHour
            keepWallTimeInvariant = false
        case F.minute:
            delta *= 60000
            keepWallTimeInvariant = false
        case F.second:
            delta *= 1000
            keepWallTimeInvariant = false
        case F.millisecond, F.millisecondsInDay:
            keepWallTimeInvariant = false
        default:
            status = U_ILLEGAL_ARGUMENT_ERROR
            return
        }

        var prevOffset = 0
        var prevWallTime = 0
        if keepWallTimeInvariant {
            prevOffset = get(F.dstOffset, &status) + get(F.zoneOffset, &status)
            prevWallTime = get(F.millisecondsInDay, &status)
        }
        setTimeInMillis(getTimeInMillis(&status) + delta, &status)
        if keepWallTimeInvariant {
            var newWallTime = get(F.millisecondsInDay, &status)
            if newWallTime != prevWallTime {
                let t = time
                let newOffset = get(F.dstOffset, &status) + get(F.zoneOffset, &status)
                if newOffset != prevOffset {
                    var adjAmount = prevOffset - newOffset
                    adjAmount = adjAmount >= 0 ? adjAmount % Int(oneDay) : -(-adjAmount % Int(oneDay))
                    if adjAmount != 0 {
                        setTimeInMillis(t + Double(adjAmount), &status)
                        newWallTime = get(F.millisecondsInDay, &status)
                    }
                    if newWallTime != prevWallTime && adjAmount < 0 {
                        // UCAL_WALLTIME_LAST
                        setTimeInMillis(t, &status)
                    }
                }
            }
        }
    }

    mutating func roll(_ field: Int, _ amount: Int, _ status: inout UErrorCode) {
        guard status.isSuccess else { return }
        if field == F.month || field == F.ordinalMonth {
            if case .vietnamese = rules { return offsetMonth(amount, wrapping: true, &status) }
            guard case .hindu(let rules) = rules, rules.kind != .solar else {
                return calendarRoll(field, amount, &status)
            }
            // HinduLunarCalendar::roll: its isLeapYear member is never set, so a year has 12
            // months; the fields are computed for the target day and the time is left as is.
            guard amount != 0 else { return }
            let day = get(F.julianDay, &status)
            guard status.isSuccess else { return }
            let m = get(F.month, &status)
            guard status.isSuccess else { return }
            var newM = (m + amount) % 12
            if newM < 0 {
                newM += 12
            }
            let targetDay = day + _hinduInt32(Double(newM - m) * _HinduAstronomy.synodicMonth)
            handleComputeFields(targetDay, &status)
            return
        }
        calendarRoll(field, amount, &status)
    }

    private mutating func calendarRoll(_ field: Int, _ amount: Int, _ status: inout UErrorCode) {
        guard amount != 0 else { return }
        complete(&status)
        guard status.isSuccess else { return }
        switch field {
        case F.dayOfMonth, F.amPm, F.minute, F.second, F.millisecond, F.millisecondsInDay, F.era:
            let min = getActualMinimum(field, &status)
            let max = getActualMaximum(field, &status)
            guard status.isSuccess else { return }
            let gap = max - min + 1
            var value = (internalGet(field) + amount - min) % gap
            if value < 0 {
                value += gap
            }
            set(field, value + min)
        case F.hour, F.hourOfDay:
            let start = getTimeInMillis(&status)
            let oldHour = internalGet(field)
            let max = getMaximum(field)
            var newHour = (oldHour + amount) % (max + 1)
            if newHour < 0 {
                newHour += max + 1
            }
            setTimeInMillis(start + oneHour * Double(newHour - oldHour), &status)
        case F.month, F.ordinalMonth:
            let max = getActualMaximum(F.month, &status) + 1
            var mon = (internalGet(F.month) + amount) % max
            if mon < 0 {
                mon += max
            }
            set(F.month, mon)
            pinField(F.dayOfMonth, &status)
        case F.year, F.yearWOY:
            let era = internalGet(F.era)
            var newYear = amount + internalGet(field)
            guard Self.fitsInt32(newYear) else {
                status = U_ILLEGAL_ARGUMENT_ERROR
                return
            }
            if era > 0 || newYear >= 1 {
                let maxYear = getActualMaximum(field, &status)
                if maxYear < 32768 {
                    if newYear < 1 {
                        newYear = maxYear - ((-newYear) % maxYear)
                    } else if newYear > maxYear {
                        newYear = ((newYear - 1) % maxYear) + 1
                    }
                } else if newYear < 1 {
                    newYear = 1
                }
            }
            set(field, newYear)
            pinField(F.month, &status)
            pinField(F.dayOfMonth, &status)
        case F.extendedYear:
            guard Self.fitsInt32(amount + internalGet(field)) else {
                status = U_ILLEGAL_ARGUMENT_ERROR
                return
            }
            set(field, amount + internalGet(field))
            pinField(F.month, &status)
            pinField(F.dayOfMonth, &status)
        case F.weekOfMonth, F.weekOfYear:
            let period = field == F.weekOfMonth ? F.dayOfMonth : F.dayOfYear
            var dow = internalGet(F.dayOfWeek) - firstDayOfWeek
            if dow < 0 {
                dow += 7
            }
            var fdm = (dow - internalGet(period) + 1) % 7
            if fdm < 0 {
                fdm += 7
            }
            let start = (7 - fdm) < minimalDaysInFirstWeek ? 8 - fdm : 1 - fdm
            let periodLength = getActualMaximum(period, &status)
            let ldm = (periodLength - internalGet(period) + dow) % 7
            let limit = periodLength + 7 - ldm
            let gap = limit - start
            if gap == 0 {
                status = U_INTERNAL_PROGRAM_ERROR
                return
            }
            var day = (internalGet(period) + amount * 7 - start) % gap
            if day < 0 {
                day += gap
            }
            day += start
            if day < 1 {
                day = 1
            }
            if day > periodLength {
                day = periodLength
            }
            set(period, day)
            if field == F.weekOfYear {
                clear(F.month)
                clear(F.ordinalMonth)
            }
        case F.dayOfYear:
            let delta = Double(amount) * oneDay
            let min2 = time - Double(internalGet(F.dayOfYear) - 1) * oneDay
            let oneYear = Double(getActualMaximum(F.dayOfYear, &status)) * oneDay
            var newtime = fmod(time + delta - min2, oneYear)
            if newtime < 0 {
                newtime += oneYear
            }
            setTimeInMillis(newtime + min2, &status)
        case F.dayOfWeek, F.dowLocal:
            let delta = Double(amount) * oneDay
            var leadDays = internalGet(field) - (field == F.dayOfWeek ? firstDayOfWeek : 1)
            if leadDays < 0 {
                leadDays += 7
            }
            let min2 = time - Double(leadDays) * oneDay
            var newtime = fmod(time + delta - min2, oneWeek)
            if newtime < 0 {
                newtime += oneWeek
            }
            setTimeInMillis(newtime + min2, &status)
        case F.dayOfWeekInMonth:
            let delta = Double(amount) * oneWeek
            let preWeeks = (internalGet(F.dayOfMonth) - 1) / 7
            let postWeeks = (getActualMaximum(F.dayOfMonth, &status) - internalGet(F.dayOfMonth)) / 7
            let min2 = time - Double(preWeeks) * oneWeek
            let gap2 = oneWeek * Double(preWeeks + postWeeks + 1)
            var newtime = fmod(time + delta - min2, gap2)
            if newtime < 0 {
                newtime += gap2
            }
            setTimeInMillis(newtime + min2, &status)
        case F.julianDay:
            guard Self.fitsInt32(amount + internalGet(field)) else {
                status = U_ILLEGAL_ARGUMENT_ERROR
                return
            }
            set(field, amount + internalGet(field))
        default:
            status = U_ILLEGAL_ARGUMENT_ERROR
        }
    }

    mutating func fieldDifference(_ targetMs: Double, _ field: Int, _ status: inout UErrorCode) -> Int {
        guard status.isSuccess else { return 0 }
        var min = 0
        let startMs = getTimeInMillis(&status)
        if startMs < targetMs {
            var max = 1
            while status.isSuccess {
                setTimeInMillis(startMs, &status)
                add(field, max, &status)
                let ms = getTimeInMillis(&status)
                if ms == targetMs {
                    return max
                } else if ms > targetMs {
                    break
                } else if max < Int(Int32.max) {
                    min = max
                    max <<= 1
                    if max > Int(Int32.max) {
                        max = Int(Int32.max)
                    }
                } else {
                    status = U_ILLEGAL_ARGUMENT_ERROR
                    return 0
                }
            }
            while (max - min) > 1 && status.isSuccess {
                let t = min + (max - min) / 2
                setTimeInMillis(startMs, &status)
                add(field, t, &status)
                let ms = getTimeInMillis(&status)
                if ms == targetMs {
                    return t
                } else if ms > targetMs {
                    max = t
                } else {
                    min = t
                }
            }
        } else if startMs > targetMs {
            var max = -1
            while status.isSuccess {
                setTimeInMillis(startMs, &status)
                add(field, max, &status)
                let ms = getTimeInMillis(&status)
                if ms == targetMs {
                    return max
                } else if ms < targetMs {
                    break
                } else {
                    min = max
                    max = Int(Int32(truncatingIfNeeded: UInt32(truncatingIfNeeded: max) << 1))
                    if max == 0 {
                        status = U_ILLEGAL_ARGUMENT_ERROR
                        return 0
                    }
                }
            }
            while (min - max) > 1 && status.isSuccess {
                let t = min + (max - min) / 2
                setTimeInMillis(startMs, &status)
                add(field, t, &status)
                let ms = getTimeInMillis(&status)
                if ms == targetMs {
                    return t
                } else if ms < targetMs {
                    max = t
                } else {
                    min = t
                }
            }
        }
        setTimeInMillis(startMs, &status)
        add(field, min, &status)
        return status.isSuccess ? min : 0
    }
}
