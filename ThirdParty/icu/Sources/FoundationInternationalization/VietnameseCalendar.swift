// SPDX-License-Identifier: Unicode-3.0
// © 2016 and later: Unicode, Inc. and others.
// License & terms of use: http://www.unicode.org/copyright.html
// Copyright (C) 2025 Apple Inc. All Rights Reserved.
// Copyright (C) 2007-2014, 2003-2008, International Business Machines Corporation and others.
// All Rights Reserved.
//
// Adapted from apple-oss-distributions/ICU at ICU-76142.2:
// `icu/icu4c/source/i18n/vietnamesecal.cpp`, `icu/icu4c/source/i18n/chnsecal.cpp` and
// `icu/icu4c/source/i18n/gregoimp.cpp`. Changed by Nashi: the Vietnamese settings and
// the rules they select, in Swift. Day numbers here are local days since 1970-01-01.

#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif

enum _VietnameseCalendar {
    typealias Astronomy = _VietnameseAstronomy
    static let epoch = -2636
    private static let dayMillis = 86400000.0
    private static let synodicGap = 25

    // The transition is specified in pre-transition standard time. This zone is
    // used only for astronomy, independent of the calendar's civil time zone.
    private static func offset(_ millis: Double) -> Double {
        let transition = Double(1968 - 1970) * 365 * dayMillis - 8 * 3600000
        return millis < transition ? 8 * 3600000 : 7 * 3600000
    }

    private static func midnight(_ day: Int) -> Double {
        let millis = Double(day) * dayMillis
        return millis - offset(millis)
    }

    private static func localDay(_ millis: Double) -> Int {
        _hinduInt32(floor((millis + offset(millis)) / dayMillis))
    }

    private static func quotient(_ n: Int, _ divisor: Int) -> Int {
        n / divisor - (n % divisor < 0 ? 1 : 0)
    }

    private static func gregorianYear(_ day: Int) -> Int {
        let days = day + (2440588 - 1721426)
        let cycles = quotient(days, 146097)
        let within = days - cycles * 146097
        let centuries = within / 36524
        let quadrennia = within % 36524 / 1461
        let years = within % 36524 % 1461 / 365
        let year = cycles * 400 + centuries * 100 + quadrennia * 4 + years
        return centuries == 4 || years == 4 ? year : year + 1
    }

    private static func januaryFirst(_ year: Int) -> Int {
        let y = year - 1
        return 365 * y + quotient(y, 4) - quotient(y, 100) + quotient(y, 400) + (1721426 - 2440588)
    }

    // chnsecal.cpp uses this solstice shortcut for every setting, including Vietnamese.
    private static let solsticeAdjustment = [
        0x0001, 0x0444, 0x0000, 0x8880, 0x0000, 0x1100, 0x0011,
        0x2200, 0x0022, 0x4000, 0x0444, 0x8000, 0x0088,
    ]

    private static func solstice(_ year: Int) -> Int {
        if (1900...2100).contains(year) {
            let i = year - 1900
            let adjustment = (solsticeAdjustment[i / 16] >> (i % 16)) & 1
            return Int(365.243 * Double(i) - 0.3) - 25211 - adjustment
        }
        let decemberFirst = januaryFirst(year + 1) - 31
        return localDay(Astronomy.winterSolstice(after: midnight(decemberFirst)))
    }

    private static func moon(_ day: Int, after: Bool) -> Int {
        localDay(Astronomy.newMoon(midnight(day), after: after))
    }

    static func nextMoon(_ start: Int) -> Int { moon(start + synodicGap, after: true) }

    private static func months(_ from: Int, _ to: Int) -> Int {
        Int((Double(to - from) / Astronomy.synodicMonth).rounded())
    }

    private static func majorTerm(_ day: Int) -> Int {
        let term = (Int(6 * Astronomy.sunLongitude(midnight(day)) / .pi) + 2) % 12
        return term == 0 ? 12 : term
    }

    private static func lacksMajorTerm(_ start: Int) -> Bool {
        majorTerm(start) == majorTerm(nextMoon(start))
    }

    private static func hasLeapMonth(from first: Int, through last: Int) -> Bool {
        var start = last
        while start >= first {
            if lacksMajorTerm(start) { return true }
            let previous = moon(start - synodicGap, after: false)
            guard previous < start else { break }
            start = previous
        }
        return false
    }

    // Vietnamese always derives New Year from the moons between solstices.
    static func newYear(_ year: Int) -> Int {
        let first = moon(solstice(year - 1) + 1, after: true)
        let second = nextMoon(first)
        let last = moon(solstice(year) + 1, after: false)
        if months(first, last) == 12 && (lacksMajorTerm(first) || lacksMajorTerm(second)) {
            return nextMoon(second)
        }
        return second
    }

    struct DateFields {
        let extendedYear, cycle, year, month, ordinalMonth, day, dayOfYear: Int
        let leapMonth, leapBetweenSolstices: Bool
    }

    static func fields(_ day: Int) -> DateFields {
        let year = gregorianYear(day)
        let winter = solstice(year)
        let before = day < winter ? solstice(year - 1) : winter
        let after = day < winter ? winter : solstice(year + 1)
        let first = moon(before + 1, after: true)
        let last = moon(after + 1, after: false)
        let current = moon(day + 1, after: false)
        let extra = months(first, last) == 12
        var month = months(first, current)
        if extra && hasLeapMonth(from: first, through: current) { month -= 1 }
        if month < 1 { month += 12 }
        let leap = extra && lacksMajorTerm(current)
            && !hasLeapMonth(from: first, through: moon(current - synodicGap, after: false))
        var start = newYear(year)
        if day < start { start = newYear(year - 1) }
        var ordinal = months(start, current)
        if ordinal < 0 { ordinal += 12 }
        let julyFirst = januaryFirst(year + 1) - 184
        let extended = year - epoch + (month < 11 || day >= julyFirst ? 1 : 0)
        let cycle = quotient(extended - 1, 60)
        return DateFields(extendedYear: min(max(extended, -5000000), 5000000),
                          cycle: cycle + 1, year: extended - 60 * cycle, month: month - 1,
                          ordinalMonth: ordinal, day: day - current + 1, dayOfYear: day - start + 1,
                          leapMonth: leap, leapBetweenSolstices: extra)
    }

    static func monthStart(_ extendedYear: Int, _ month: Int, leap: Bool) -> Int? {
        let years = quotient(month, 12)
        let year = extendedYear + years + epoch - 1
        let month = month - years * 12
        guard Int32(exactly: januaryFirst(year)) != nil,
              Int32(exactly: januaryFirst(year + 1) - 31) != nil else { return nil }
        let candidate = moon(newYear(year) + month * 29, after: true)
        let info = fields(candidate)
        return month == info.month && leap == info.leapMonth ? candidate : nextMoon(candidate)
    }

    static func rollDelta(_ amount: Int, start: Int, month: Int, leap: Bool, extra: Bool) -> Int? {
        var index = month
        if extra {
            let estimate = start - Int(Astronomy.synodicMonth * (Double(month) - 0.5))
            if leap || hasLeapMonth(from: moon(estimate, after: true), through: start) { index += 1 }
        }
        guard Int32(exactly: index + amount) != nil else { return nil }
        let count = extra ? 13 : 12
        let target = (index + amount) % count
        return (target < 0 ? target + count : target) - index
    }

    static func offsetMonth(_ start: Int, by amount: Int) -> Int? {
        let estimate = Double(start) + Astronomy.synodicMonth * (Double(amount) - 0.5)
        guard estimate >= Double(Int32.min), estimate <= Double(Int32.max) else { return nil }
        return moon(Int(estimate), after: true)
    }
}
