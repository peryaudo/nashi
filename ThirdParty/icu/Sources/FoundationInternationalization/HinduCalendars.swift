// SPDX-License-Identifier: Unicode-3.0
// © 2016 and later: Unicode, Inc. and others.
// License & terms of use: http://www.unicode.org/copyright.html
// Copyright (C) 2007-2023, International Business Machines Corporation and others.
// All Rights Reserved.
//
// The rules of the nine Hindu calendars of iOS (bangla, gujarati, kannada, malayalam, marathi,
// odia, tamil, telugu, vikram), adapted from apple-oss-distributions/ICU at the tag ICU-76142.2:
// `icu/icu4c/source/i18n/hinducal.cpp` and `icu/icu4c/source/i18n/hinducal.h` (the conversions
// between a day and a Hindu date, the month starts, the regional offsets and the tables of month
// starts). Changed by Nashi: written in Swift, with one structure of rules in
// place of a class for each calendar. A "julian day" here is ICU's (2440588 is 1970-01-01).

#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif

struct _HinduDate: Equatable {
    var year: Int
    var month: Int
    var leapMonth: Bool
    var day: Int
    var leapDay: Bool
}

struct _HinduCalendarRules: Sendable {
    enum Kind: Sendable { case amanta, purnimanta, solar }
    enum Transition: Sendable { case midday, sundial1312, sunrise, astronomicalSunset }

    let kind: Kind
    let yearOffset: Int
    let monthOffset: Int
    let transition: Transition
    let tableBaseYear: Int
    let table: [Int]

    /// The rules of a calendar identifier ("vikram", ...), nil for any other identifier.
    init?(identifier: String) {
        typealias A = _HinduAstronomy
        switch identifier {
        case "vikram": self.init(.purnimanta, A.vikramOffset, 0)
        case "gujarati": self.init(.amanta, A.vikramOffset, -7)
        case "kannada", "marathi", "telugu": self.init(.amanta, A.sakaOffset, 0)
        case "bangla": self.init(.solar, A.banglaOffset, 0, .midday, 1429, _HinduCalendarRules.banglaMonthStarts)
        case "malayalam": self.init(.solar, A.malayalamOffset, -4, .sundial1312, 1190, _HinduCalendarRules.malayalamMonthStarts)
        case "odia": self.init(.solar, A.odiaOffset, 7, .sunrise, 1421, _HinduCalendarRules.odiaMonthStarts)
        case "tamil": self.init(.solar, A.tamilOffset, 0, .astronomicalSunset, 1936, _HinduCalendarRules.tamilMonthStarts)
        default: return nil
        }
    }

    private init(_ kind: Kind, _ yearOffset: Int, _ monthOffset: Int, _ transition: Transition = .midday, _ tableBaseYear: Int = 0, _ table: [Int] = []) {
        self.kind = kind
        self.yearOffset = yearOffset
        self.monthOffset = monthOffset
        self.transition = transition
        self.tableBaseYear = tableBaseYear
        self.table = table
    }

    // Ujjain, the location of every computation: latitude 23°9', longitude 75°46', and the
    // offset of its time from universal time, as a fraction of a day.
    static let latitudeDegrees = 23.0
    static let latitude = 23.0 + 9.0 / 60.0
    static let longitude = 75.0 + 46.0 / 60.0
    static let hours = (5 + 461.0 / 9000.0) / 24.0
    static let ujjainOffset = 0.0

    // MARK: Lunisolar calendars

    func lunarFromFixed(_ julianDay: Int) -> _HinduDate {
        typealias A = _HinduAstronomy
        let date = julianDay - (A.rdOffset + 1)
        let lat = Self.latitudeDegrees
        let critical = A.sunrise(date, Self.ujjainOffset, lat)
        var day = A.lunarDayFromMoment(critical)
        var leapDay = day == A.lunarDayFromMoment(A.sunrise(date - 1, Self.ujjainOffset, lat))
        let lastNewMoon = A.newMoonBefore(critical)
        let nextNewMoon = A.newMoonBefore(floor(lastNewMoon) + 35)
        let solarMonth = A.zodiac(lastNewMoon)
        let leapMonth = solarMonth == A.zodiac(nextNewMoon)
        var month = (solarMonth + 1) % 12
        var year = A.calendarYear(Double(month <= 2 ? date + 180 : date)) - A.lunarEra
        if kind == .purnimanta && !leapMonth {
            if day <= A.amantaOffset {
                day += A.amantaOffset
            } else {
                day -= A.amantaOffset
                month += 1
                if month == 12 {
                    month = 0
                    year += 1
                }
            }
        }
        year = year + yearOffset - A.vikramOffset
        let correction = A.vikramDayOffset(date)
        if correction != 0 {
            day += correction
            if day == 31 {
                day = 1
                month += 1
                if month == 12 {
                    month = 0
                    year += 1
                }
            } else if day == 0 {
                day = 30
                month -= 1
                if month == -1 {
                    month = 11
                    year -= 1
                }
            }
        }
        if A.updateRepeatedDay(date) == 1 {
            leapDay = !leapDay
        }
        month += monthOffset
        if month < 0 {
            month += 12
            year -= 1
        } else if month > 11 {
            month -= 12
            year += 1
        }
        return _HinduDate(year: year, month: month, leapMonth: leapMonth, day: day, leapDay: leapDay)
    }

    /// The julian day of January 1 of a year of ICU's Gregorian calendar (Julian before 1583).
    static func gregorianJanuaryFirst(_ year: Int) -> Int {
        let y = year - 1
        var julianDay = 365 * y + Self.floorDivide(y, 4) + (1721426 - 3)
        if year > 1582 {
            julianDay += Self.floorDivide(y, 400) - Self.floorDivide(y, 100) + 2
        }
        return julianDay + 1
    }

    static func floorDivide(_ numerator: Int, _ denominator: Int) -> Int {
        numerator >= 0 ? numerator / denominator : ((numerator + 1) / denominator) - 1
    }

    func lunarNewYear(_ gregorianYear: Int) -> Int {
        typealias A = _HinduAstronomy
        let januaryFirst = Double(Self.gregorianJanuaryFirst(gregorianYear) - A.rdOffset)
        let mina = A.solarLongitudeAtOrAfter(330.0, januaryFirst)
        let newMoon = A.lunarDayAtOrAfter(1.0, mina)
        let hDay = _hinduInt32(floor(newMoon))
        let critical = A.sunrise(hDay, Self.ujjainOffset, Self.latitudeDegrees)
        let early = newMoon < critical || A.lunarDayFromMoment(A.sunrise(hDay + 1, Self.ujjainOffset, Self.latitudeDegrees)) == 2
        return hDay + (early ? 0 : 1)
    }

    /// handleComputeMonthStart of the lunisolar calendars: the julian day before the first day
    /// of the month (zero-based) of the extended year, or of the year when `useMonth` is false.
    func lunarMonthStart(_ extendedYear: Int, _ month: Int, _ useMonth: Bool) -> Int {
        typealias A = _HinduAstronomy
        if kind == .purnimanta {
            if extendedYear > 1957 && extendedYear < 2157, let start = A.monthStart(year: extendedYear, month: month) {
                return start
            }
            return amantaMonthStart(extendedYear, month, useMonth) - A.amantaOffset
        }
        return amantaMonthStart(extendedYear, month, useMonth)
    }

    private func amantaMonthStart(_ extendedYear: Int, _ month: Int, _ useMonth: Bool) -> Int {
        typealias A = _HinduAstronomy
        var eyear = extendedYear
        var month = month - monthOffset
        if month < 0 || month > 11 {
            let quotient = floor(Double(month) / 12.0)
            eyear += _hinduInt32(quotient)
            month = _hinduInt32(Double(month) - quotient * 12.0)
        }
        var date = lunarNewYear(eyear - yearOffset)
        var lastNewMoon = Double(date)
        if useMonth {
            date += A.amantaOffset
            while true {
                let critical = A.sunrise(date, Self.ujjainOffset, Self.latitudeDegrees)
                lastNewMoon = A.newMoonBefore(critical)
                let calculatedMonth = (A.zodiac(lastNewMoon) + 1) % 12
                if calculatedMonth >= month {
                    break
                }
                date = _hinduInt32(lastNewMoon + 45)
            }
        }
        return _hinduInt32(lastNewMoon + Double(A.rdOffset))
    }

    /// handleGetMonthLength of the lunisolar calendars.
    func lunarMonthLength(_ extendedYear: Int, _ month: Int) -> Int {
        let thisStart = lunarMonthStart(extendedYear, month, true)
        let nextStart = month == 11 ? lunarMonthStart(extendedYear + 1, 0, true) : lunarMonthStart(extendedYear, month + 1, true)
        var length = nextStart - thisStart
        if length == 0 {
            length = lunarMonthStart(extendedYear, month + 2, true) - thisStart
        }
        if length >= 58 && length <= 60 {
            length = length == 58 ? length - 29 : length - 30
        }
        return length
    }

    // MARK: Solar calendars

    func dayTransition(_ date: Int) -> Double {
        typealias A = _HinduAstronomy
        switch transition {
        case .midday:
            return Double(date) + 0.5
        case .sundial1312:
            return A.standardFromSundial(Double(date) + (13.0 + (12.0 / 60.0)) / 24.0, Self.ujjainOffset, Self.latitudeDegrees)
        case .sunrise:
            return A.sunrise(date + 1, Self.ujjainOffset, Self.latitude)
        case .astronomicalSunset:
            return A.astroSunset(date, Self.longitude, Self.latitude, Self.hours)
        }
    }

    private var astronomical: Bool { transition == .astronomicalSunset }

    func solarZodiac(_ critical: Double) -> Int {
        astronomical ? _HinduAstronomy.siderealZodiac(critical) : _HinduAstronomy.zodiac(critical)
    }

    private func solarCalendarYear(_ critical: Double) -> Int {
        astronomical ? _HinduAstronomy.astroCalendarYear(critical) : _HinduAstronomy.calendarYear(critical)
    }

    private func solarLongitude(_ critical: Double) -> Double {
        astronomical ? _HinduAstronomy.siderealSolarLongitude(critical) : _HinduAstronomy.solarLongitudeHindu(critical)
    }

    private var siderealYear: Double {
        astronomical ? _HinduAstronomy.meanSiderealYear : _HinduAstronomy.siderealYear
    }

    func solarFromFixed(_ julianDay: Int) -> _HinduDate {
        if let looked = solarFromTable(julianDay) {
            return looked
        }
        typealias A = _HinduAstronomy
        let date = julianDay - (A.rdOffset + 1)
        let critical = dayTransition(date)
        var month = solarZodiac(critical)
        var year = solarCalendarYear(critical) - A.solarEra
        let approx = Double(date) - 3.0 - fmod(floor(solarLongitude(critical)), 30)
        var start = _hinduInt32(approx)
        let wanted = solarZodiac(critical)
        while solarZodiac(dayTransition(start)) != wanted {
            start += 1
        }
        let day = date - start + 1
        year -= yearOffset
        month += monthOffset
        if month < 0 {
            month += 12
            year -= 1
        } else if month > 11 {
            month -= 12
            year += 1
        }
        return _HinduDate(year: year, month: month, leapMonth: false, day: day, leapDay: false)
    }

    private func solarFromTable(_ julianDay: Int) -> _HinduDate? {
        let date = julianDay - (_HinduAstronomy.rdOffset + 1)
        guard let first = table.first, let last = table.last, date >= first, date < last else {
            return nil
        }
        var lo = 0, hi = table.count
        while lo < hi {
            let mid = (lo + hi) / 2
            if table[mid] < date { lo = mid + 1 } else { hi = mid }
        }
        let index = table[lo] == date ? lo : lo - 1
        return _HinduDate(year: tableBaseYear + index / 12, month: index % 12, leapMonth: false, day: date - table[index] + 1, leapDay: false)
    }

    /// handleComputeMonthStart of the solar calendars.
    func solarMonthStart(_ extendedYear: Int, _ month: Int, _ useMonth: Bool) -> Int {
        var eyear = extendedYear
        var month = useMonth ? month : 0
        if month < 0 || month > 11 {
            let quotient = floor(Double(month) / 12.0)
            eyear += _hinduInt32(quotient)
            month = _hinduInt32(Double(month) - quotient * 12.0)
        }
        if !table.isEmpty && eyear >= tableBaseYear && eyear < tableBaseYear + table.count / 12 {
            return table[(eyear - tableBaseYear) * 12 + month] + _HinduAstronomy.rdOffset
        }
        return computedSolarMonthStart(eyear, month)
    }

    private func computedSolarMonthStart(_ extendedYear: Int, _ month: Int) -> Int {
        typealias A = _HinduAstronomy
        var eyear = extendedYear
        var month = month - monthOffset
        if month < 0 {
            month += 12
            eyear -= 1
        } else if month > 11 {
            month -= 12
            eyear += 1
        }
        eyear += yearOffset
        let start = _hinduInt32(floor((Double(eyear + A.solarEra) + Double(month) / 12) * siderealYear)) + A.epochYear
        var monthStart = start - 3
        while solarZodiac(dayTransition(monthStart)) != month {
            monthStart += 1
        }
        return monthStart + A.rdOffset
    }

    // MARK: Tables of month starts (rata die of the first day of each month, from month 1 of the
    // base year; the last entry ends the range the table covers)

    static let banglaMonthStarts: [Int] = [
    738260, 738291, 738322, 738354, 738385, 738416, 738447, 738477, 738506, 738536, 738565, 738595,
    738625, 738656, 738688, 738719, 738751, 738782, 738812, 738842, 738872, 738901, 738930, 738960,
    738990, 739021, 739053, 739084, 739116, 739147, 739177, 739207, 739237, 739266, 739296, 739325,
    739356, 739387, 739418, 739450, 739481, 739512, 739543, 739573, 739602, 739631, 739661, 739691,
    739721, 739752, 739783, 739815, 739847, 739878, 739908, 739938, 739967, 739997, 740026, 740056,
    740086, 740117, 740149, 740180, 740212, 740243, 740273, 740303, 740333, 740362, 740391, 740421,
    740452, 740482, 740514, 740546, 740577, 740608, 740638, 740668, 740698, 740727, 740757, 740786,
    740817, 740848, 740879, 740911, 740942, 740973, 741004, 741034, 741063, 741092, 741122, 741152,
    741182
    ]

    static let malayalamMonthStarts: [Int] = [
    735462, 735493, 735524, 735554, 735583, 735613, 735642, 735672, 735703, 735733, 735765, 735796,
    735827, 735858, 735889, 735919, 735949, 735978, 736008, 736037, 736068, 736099, 736130, 736161,
    736193, 736224, 736254, 736284, 736314, 736343, 736373, 736403, 736433, 736464, 736495, 736527,
    736558, 736589, 736619, 736649, 736679, 736709, 736738, 736768, 736798, 736829, 736860, 736892,
    736923, 736954, 736985, 737015, 737044, 737074, 737103, 737133, 737164, 737194, 737226, 737257,
    737288, 737319, 737350, 737380, 737410, 737439, 737469, 737498, 737529, 737560, 737591, 737622,
    737654, 737685, 737715, 737745, 737775, 737804, 737834, 737864, 737894, 737925, 737956, 737988,
    738019, 738050, 738081, 738111, 738140, 738170, 738199, 738229, 738259, 738290, 738321, 738353,
    738384, 738415, 738446, 738476, 738505, 738535, 738564, 738594, 738625, 738655, 738687, 738718,
    738750, 738781, 738811, 738841, 738871, 738900, 738930, 738959, 738990, 739021, 739052, 739083,
    739115, 739146, 739176, 739206, 739236, 739265, 739295, 739325, 739355, 739386, 739417, 739449,
    739480, 739511, 739542, 739572, 739601, 739631, 739660, 739690, 739720, 739751, 739782, 739814,
    739845, 739876, 739907, 739937, 739966, 739996, 740025, 740055, 740086, 740116, 740148, 740179,
    740211, 740242, 740272, 740302, 740332, 740361, 740391, 740420, 740451, 740482, 740513, 740544,
    740576, 740607, 740637, 740667, 740697, 740726, 740756, 740786, 740816, 740847, 740878, 740910,
    740941, 740972, 741003, 741033, 741062, 741092, 741121, 741151, 741181, 741212, 741243, 741275,
    741306, 741337, 741368, 741398, 741427, 741457, 741486, 741516, 741547, 741577, 741609, 741640,
    741672, 741703, 741733, 741763, 741793, 741822, 741852, 741882, 741912, 741943, 741974, 742005,
    742037, 742068, 742098, 742128, 742158, 742187, 742217, 742247, 742277, 742308, 742339, 742371,
    742402, 742433, 742464, 742494, 742523, 742553, 742582, 742612, 742642, 742673, 742705, 742736,
    742767, 742798, 742829, 742859, 742888, 742918, 742947, 742977, 743008, 743039, 743070, 743101,
    743133
    ]

    static let odiaMonthStarts: [Int] = [
    735128, 735158, 735188, 735218, 735247, 735277, 735307, 735337, 735368, 735399, 735430, 735462,
    735493, 735523, 735553, 735583, 735612, 735642, 735672, 735702, 735733, 735764, 735796, 735827,
    735858, 735889, 735919, 735948, 735978, 736007, 736037, 736067, 736098, 736130, 736161, 736192,
    736223, 736254, 736284, 736313, 736343, 736372, 736402, 736433, 736464, 736495, 736526, 736558,
    736589, 736619, 736649, 736679, 736708, 736738, 736768, 736798, 736829, 736860, 736892, 736923,
    736954, 736984, 737014, 737044, 737073, 737103, 737133, 737163, 737194, 737225, 737257, 737288,
    737319, 737350, 737380, 737409, 737439, 737468, 737498, 737528, 737559, 737591, 737622, 737653,
    737684, 737715, 737745, 737774, 737804, 737833, 737863, 737894, 737925, 737956, 737987, 738019,
    738050, 738080, 738110, 738140, 738169, 738199, 738229, 738259, 738290, 738321, 738353, 738384,
    738415, 738445, 738475, 738505, 738534, 738564, 738594, 738624, 738655, 738686, 738718, 738749,
    738780, 738811, 738841, 738870, 738900, 738929, 738959, 738989, 739020, 739052, 739083, 739114,
    739145, 739176, 739206, 739235, 739265, 739294, 739324, 739355, 739386, 739417, 739448, 739480,
    739511, 739541, 739571, 739601, 739630, 739660, 739690, 739720, 739751, 739782, 739814, 739845,
    739876, 739906, 739936, 739966, 739995, 740025, 740055, 740085, 740116, 740147, 740179, 740210,
    740241, 740272, 740302, 740331, 740361, 740390, 740420, 740450, 740481, 740513, 740544, 740575,
    740606, 740637, 740667, 740697, 740726, 740756, 740785, 740816, 740847, 740878, 740909, 740941,
    740972, 741002, 741032, 741062, 741091, 741121, 741151, 741181, 741212, 741243, 741275, 741306,
    741337, 741367, 741397, 741427, 741456, 741486, 741516, 741546, 741577, 741608, 741640, 741671,
    741702, 741733, 741763, 741792, 741822, 741851, 741881, 741911, 741942, 741974, 742005, 742036,
    742067, 742098, 742128, 742158, 742187, 742217, 742246, 742277, 742308, 742339, 742370, 742402,
    742433, 742463, 742493, 742523, 742552, 742582, 742612, 742642, 742673, 742704, 742736, 742767,
    742798
    ]

    static let tamilMonthStarts: [Int] = [
    735337, 735368, 735399, 735431, 735462, 735493, 735524, 735554, 735583, 735613, 735642, 735672,
    735702, 735733, 735764, 735796, 735827, 735858, 735889, 735919, 735948, 735978, 736007, 736037,
    736068, 736098, 736130, 736161, 736192, 736224, 736254, 736284, 736314, 736343, 736373, 736402,
    736433, 736464, 736495, 736526, 736558, 736589, 736619, 736649, 736679, 736708, 736738, 736768,
    736798, 736829, 736860, 736892, 736923, 736954, 736985, 737015, 737044, 737074, 737103, 737133,
    737163, 737194, 737225, 737257, 737288, 737319, 737350, 737380, 737409, 737439, 737468, 737498,
    737529, 737559, 737591, 737622, 737654, 737685, 737715, 737745, 737775, 737804, 737834, 737863,
    737894, 737925, 737956, 737987, 738019, 738050, 738080, 738110, 738140, 738169, 738199, 738229,
    738259, 738290, 738321, 738353, 738384, 738415, 738446, 738476, 738505, 738535, 738564, 738594,
    738624, 738655, 738686, 738718, 738749, 738780, 738811, 738841, 738870, 738900, 738929, 738959,
    738990, 739020, 739052, 739083, 739115, 739146, 739176, 739206, 739236, 739265, 739295, 739325,
    739355, 739386, 739417, 739448, 739480, 739511, 739541, 739571, 739601, 739630, 739660, 739690,
    739720, 739751, 739782, 739814, 739845, 739876, 739907, 739937, 739966, 739996, 740025, 740055,
    740085, 740116, 740147, 740179, 740210, 740241, 740272, 740302, 740331, 740361, 740390, 740420,
    740451, 740481, 740513, 740544, 740576, 740607, 740637, 740667, 740697, 740726, 740756, 740786,
    740816, 740847, 740878, 740909, 740941, 740972, 741002, 741032, 741062, 741091, 741121, 741151,
    741181, 741212, 741243, 741275, 741306, 741337, 741368, 741398, 741427, 741457, 741486, 741516,
    741546, 741577, 741609, 741640, 741671, 741702, 741733, 741763, 741792, 741822, 741851, 741881,
    741912, 741943, 741974, 742005, 742037, 742068, 742098, 742128, 742158, 742187, 742217, 742247,
    742277, 742308, 742339, 742370, 742402, 742433, 742463, 742493, 742523, 742552, 742582, 742612,
    742642, 742673, 742704, 742736, 742767, 742798, 742829, 742859, 742888, 742918, 742947, 742977,
    743007
    ]
}
