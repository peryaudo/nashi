// SPDX-License-Identifier: Apache-2.0
// The astronomy of the Hindu calendars of iOS, adapted from apple-oss-distributions/ICU at the tag
// ICU-76142.2 (`icu/icu4c/source/i18n/astro.cpp` and `astro.h`, the functions of
// CalendarAstronomer that `hinducal.cpp` calls, with their tables). The source is
// Copyright Unicode, Inc. and others, under the Unicode License V3; the record is in
// THIRD_PARTY_NOTICES.md. Every computation is the source's, with the C conversions it makes
// (a double stored in an int32_t is truncated toward zero, an int divided by an int is an int).

#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif

/// A double stored in an `int32_t`, as the C sources do: truncated toward zero; NaN is 0 and a
/// value out of range saturates, as the conversion instruction of arm64 gives.
@inline(__always)
func _hinduInt32(_ value: Double) -> Int {
    if value.isNaN { return 0 }
    if value >= 2147483647.0 { return Int(Int32.max) }
    if value <= -2147483648.0 { return Int(Int32.min) }
    return Int(value)
}

enum _HinduAstronomy {
    static let epochYear = -1132959                 // HINDU_EPOCH_YEAR
    static let rdOffset = 1721424                   // RD_OFFSET
    static let amantaOffset = 15
    static let vikramOffset = 57
    static let sakaOffset = -78
    static let banglaOffset = 515
    static let malayalamOffset = 746
    static let odiaOffset = 515
    static let tamilOffset = 0
    static let monthStartTableLow = 1956
    static let monthStartTableHigh = 2156
    static let synodicGap = 31
    static let siderealYear = 365 + (279457.0 / 1080000.0)
    static let meanSiderealYear = 365.25636
    static let lunarEra = 3044
    static let solarEra = 3179
    static let creation = Double(epochYear) - 1955880000.0 * siderealYear
    static let siderealMonth = 27 + (4644439.0 / 14438334.0)
    static let synodicMonth = 29 + (7087771.0 / 13358334.0)
    static let anomalisticYear = 1577917828000.0 / (4320000000.0 - 387.0)
    static let anomalisticMonth = 1577917828.0 / (57753336.0 - 488199.0)
    static let siderealStart = 336.13605103141113734

    // MARK: Helpers

    static func hr(_ x: Double) -> Double { x / 24.0 }

    /// astro.cpp's modLisp: fmod(a + b, b).
    static func modLisp(_ a: Double, _ b: Double) -> Double { fmod(a + b, b) }

    static func mod3(_ x: Double, _ a: Double, _ b: Double) -> Double {
        a == b ? x : a + modLisp(x - a, b - a)
    }

    static func mod360(_ angle: Double) -> Double {
        let result = modLisp(angle, 360.0)
        return result < 0 ? result + 360.0 : result
    }

    static func angle(_ d: Int, _ m: Int, _ s: Double) -> Double {
        Double(d) + (Double(m) + (s / 60.0)) / 60.0
    }

    static func degreesFromRadians(_ theta: Double) -> Double { mod360(theta * 180.0 / Double.pi) }
    static func radiansFromDegrees(_ theta: Double) -> Double { mod360(theta) * Double.pi / 180.0 }
    static func sinDegrees(_ theta: Double) -> Double { sin(radiansFromDegrees(theta)) }
    static func cosDegrees(_ theta: Double) -> Double { cos(radiansFromDegrees(theta)) }
    static func tanDegrees(_ theta: Double) -> Double { tan(radiansFromDegrees(theta)) }
    static func arcsinDegrees(_ x: Double) -> Double { degreesFromRadians(asin(x)) }

    static func arctanDegrees(_ y: Double, _ x: Double) -> Double {
        if x == 0.0 && y == 0.0 { return Double.nan }
        if x == 0.0 { return y > 0 ? 90.0 : -90.0 }
        let alpha = degreesFromRadians(atan(y / x))
        return x >= 0.0 ? mod360(alpha) : mod360(alpha + 180.0)
    }

    static func poly(_ x: Double, _ a: [Double]) -> Double {
        var result = 0.0
        for coefficient in a.reversed() { result = coefficient + x * result }
        return result
    }

    // MARK: The Hindu sine table

    /// sinDegrees of the Angle {0, minutes, 0}.
    static func sinAngleMinutes(_ minutes: Int) -> Double {
        sin(Double(minutes) * Double.pi / (180.0 * 60.0))
    }

    static func sineTable(_ entry: Int) -> Double {
        let exact = 3438 * sinAngleMinutes(225 * entry)
        let error = 0.215 * copysign(1.0, exact) * copysign(1.0, abs(exact) - 1716.0)
        return (exact + error).rounded(.toNearestOrAwayFromZero) / 3438
    }

    static func sine(_ theta: Double) -> Double {
        let entry = theta / angle(0, 225, 0)
        let fraction = modLisp(entry, 1.0)
        return fraction * sineTable(_hinduInt32(ceil(entry))) + (1.0 - fraction) * sineTable(_hinduInt32(floor(entry)))
    }

    static func arcsin(_ amp: Double) -> Double {
        if amp < 0 { return -arcsin(-amp) }
        var pos = 0
        while amp > sineTable(pos) { pos += 1 }
        let below = sineTable(pos - 1)
        if sineTable(pos) - below == 0.0 { return 0.0 }
        return angle(0, 225, 0) * (Double(pos - 1) + (amp - below) / (sineTable(pos) - below))
    }

    // MARK: The Surya Siddhanta model

    static func meanPosition(_ tee: Double, _ period: Double) -> Double {
        360.0 * modLisp((tee - creation) / period, 1.0)
    }

    static func truePosition(_ tee: Double, _ period: Double, _ size: Double, _ anomalistic: Double, _ change: Double) -> Double {
        let lambda = meanPosition(tee, period)
        let offset = sine(meanPosition(tee, anomalistic))
        let contraction = abs(offset) * change * size
        let equation = arcsin(offset * (size - contraction))
        return modLisp(lambda - equation, 360.0)
    }

    static func solarLongitudeHindu(_ tee: Double) -> Double {
        truePosition(tee, siderealYear, 14.0 / 360.0, anomalisticYear, 1.0 / 42.0)
    }

    static func lunarLongitude(_ tee: Double) -> Double {
        truePosition(tee, siderealMonth, 32.0 / 360.0, anomalisticMonth, 1.0 / 96.0)
    }

    static func lunarPhase(_ tee: Double) -> Double {
        modLisp(lunarLongitude(tee) - solarLongitudeHindu(tee), 360.0)
    }

    static func dailyMotion(_ date: Double) -> Double {
        let meanMotion = 360 / siderealYear
        let anomaly = meanPosition(date, anomalisticYear)
        let epicycle = 14.0 / 360.0 - abs(sine(anomaly)) / 1080.0
        let entry = _hinduInt32(anomaly / (225.0 / 60.0))
        let sineTableStep = sineTable(entry + 1) - sineTable(entry)
        let factor = -3438.0 / 225.0 * sineTableStep * epicycle
        return meanMotion * (1.0 + factor)
    }

    static func equationOfTime(_ date: Double) -> Double {
        let offset = sine(meanPosition(date, anomalisticYear))
        let equationSun = offset * (57.0 + 18.0 / 60.0) * (14.0 / 360.0 - abs(offset) / 1080.0)
        return (dailyMotion(date) / 360.0) * (equationSun / 360.0) * siderealYear
    }

    static func tropicalLongitude(_ date: Double) -> Double {
        let days = date - Double(epochYear)
        let precession = 27.0 - abs(108.0 * mod3(600.0 / 1577917828.0 * days - 1.0 / 4, -1.0 / 2, 1.0 / 2))
        return modLisp(solarLongitudeHindu(date) - precession, 360.0)
    }

    static func ascensionalDifference(_ date: Double, _ latitude: Double) -> Double {
        let sinDelta = 1397.0 / 3438.0 * sine(tropicalLongitude(date))
        let diurnalRadius = sine(90.0 + arcsin(sinDelta))
        let tanPhi = sine(latitude) / sine(90.0 + latitude)
        return arcsin(-(sinDelta * tanPhi) / diurnalRadius)
    }

    static func risingSign(_ date: Double) -> Double {
        let values = [1670.0 / 1800.0, 1795.0 / 1800.0, 1935.0 / 1800.0, 1935.0 / 1800.0, 1795.0 / 1800.0, 1670.0 / 1800.0]
        return values[_hinduInt32(modLisp(tropicalLongitude(date) / 30.0, 6.0))]
    }

    static func solarSiderealDifference(_ date: Int) -> Double {
        dailyMotion(Double(date)) * risingSign(Double(date))
    }

    static func sunrise(_ date: Int, _ longitudeOffset: Double, _ latitude: Double) -> Double {
        Double(date) + hr(6) + longitudeOffset / 360.0 - equationOfTime(Double(date))
            + (1577917828.0 / 1582237828.0 / 360.0) * (ascensionalDifference(Double(date), latitude) + 0.25 * solarSiderealDifference(date))
    }

    static func sunset(_ date: Int, _ longitudeOffset: Double, _ latitude: Double) -> Double {
        Double(date) + hr(18) + longitudeOffset / 360.0 - equationOfTime(Double(date))
            + (1577917828.0 / 1582237828.0) / 360.0 * (-ascensionalDifference(Double(date), latitude) + (3.0 / 4.0) * solarSiderealDifference(date))
    }

    static func newMoonBefore(_ tee: Double) -> Double {
        let tau = tee - (1.0 / 360.0) * lunarPhase(tee) * synodicMonth
        var l = tau - 1.0, u = fmin(tee, tau + 1.0)
        while u - l > 0.0001 {
            let x = (l + u) / 2.0
            if lunarPhase(x) < 180.0 { u = x } else { l = x }
        }
        return (l + u) / 2.0
    }

    static func lunarDayFromMoment(_ tee: Double) -> Int { 1 + _hinduInt32(lunarPhase(tee) / 12.0) }

    static func zodiac(_ tee: Double) -> Int { _hinduInt32(solarLongitudeHindu(tee) / 30.0) }

    static func calendarYear(_ tee: Double) -> Int {
        _hinduInt32(((tee - Double(epochYear)) / siderealYear - solarLongitudeHindu(tee) / 360.0).rounded(.toNearestOrAwayFromZero))
    }

    static func solarLongitudeAtOrAfter(_ lambda: Double, _ tee: Double) -> Double {
        let tau = tee + siderealYear / 360 * fmod(lambda - solarLongitudeHindu(tee), 360.0)
        var l = max(tee, tau - 5.0), u = tau + 5.0
        while u - l > 1.0 / 100000.0 {
            let x = (l + u) / 2.0
            if solarLongitudeHindu(x) < lambda { l = x } else { u = x }
        }
        return (l + u) / 2.0
    }

    static func lunarDayAtOrAfter(_ k: Double, _ tee: Double) -> Double {
        let phase = (k - 1) * 12.0
        let tau = tee + (1.0 / 360.0) * modLisp(phase - lunarPhase(tee), 360.0) * synodicMonth
        var l = max(tee, tau - 2), u = tau + 2
        while u - l > 1.0 / 100000.0 {
            let x = (l + u) / 2.0
            if modLisp(lunarPhase(x) - phase, 360.0) > 180.0 { l = x } else { u = x }
        }
        return (l + u) / 2.0
    }

    static func standardFromSundial(_ tee: Double, _ longitudeOffset: Double, _ latitude: Double) -> Double {
        let date = _hinduInt32(floor(tee))
        let time = modLisp(tee, 1.0)
        let q = _hinduInt32(floor(4 * time))
        let a: Double, b: Double
        if q == 0 {
            a = sunset(date - 1, longitudeOffset, latitude)
            b = sunrise(date, longitudeOffset, latitude)
        } else if q == 3 {
            a = sunset(date, longitudeOffset, latitude)
            b = sunrise(date + 1, longitudeOffset, latitude)
        } else {
            a = sunrise(date, longitudeOffset, latitude)
            b = sunset(date, longitudeOffset, latitude)
        }
        return a + 2 * (b - a) * (time - (q == 3 ? hr(18.0) : (q == 0 ? hr(-6.0) : hr(6.0))))
    }

    // MARK: The modern astronomy of the Tamil calendar

    static func gregorianYearFromFixed(_ fixed: Int) -> Int {
        var date = fixed - 1
        var leapYear = false
        var result = 400 * _hinduInt32(floor(Double(date / 146097)))
        date = _hinduInt32(modLisp(Double(date), 146097))
        var temp = _hinduInt32(floor(Double(date / 36524)))
        result += 100 * temp
        if temp == 4 { leapYear = true }
        date = _hinduInt32(modLisp(Double(date), 36524))
        result += 4 * _hinduInt32(floor(Double(date / 1461)))
        date = _hinduInt32(modLisp(Double(date), 1461))
        temp = _hinduInt32(floor(Double(date)))
        result += temp
        if temp == 4 { leapYear = true }
        if !leapYear { result += 1 }
        return result
    }

    static func fixedFromGregorian(_ year: Int, _ month: Int, _ day: Int) -> Int {
        var result = 365 * (year - 1)
        result += _hinduInt32(floor(Double((year - 1) / 4)))
        result -= _hinduInt32(floor(Double((year - 1) / 100)))
        result += _hinduInt32(floor(Double((year - 1) / 400)))
        result += _hinduInt32(floor(Double((367 * month - 362) / 12)))
        result += day
        if month <= 2 {
            result += 0
        } else if modLisp(Double(year), 4) == 0 && modLisp(Double(year), 100) == 0 && modLisp(Double(year), 400) == 0 {
            result -= 1
        } else {
            result -= 2
        }
        return result
    }

    static func ephemerisCorrection(_ tee: Double) -> Double {
        var year = gregorianYearFromFixed(_hinduInt32(floor(tee)))
        let difference = fixedFromGregorian(year, 7, 1) - fixedFromGregorian(1900, 1, 1)
        let c = Double(difference / 36525)
        if year >= 2051 {
            let hundreds = Double((year - 1820) / 100)
            return (-20 + (32 * hundreds * hundreds) + (0.5628 * Double(2150 - year))) / 86400
        } else if year >= 2006 {
            year -= 2000
            return poly(Double(year), [62.92, 0.32217, 0.005589]) / 86400
        } else if year >= 1987 {
            year -= 2000
            return poly(Double(year), [63.86, 0.3345, -0.060374, 0.0017275, 0.000651814, 0.00002373599]) / 86400
        } else if year >= 1900 {
            return poly(c, [-0.00002, 0.000297, 0.025184, -0.181133, 0.553040, -0.861938, 0.677066, -0.212591])
        } else if year >= 1800 {
            return poly(c, [-0.000009, 0.003844, 0.083563, 0.865736, 4.867575, 15.845535, 31.332267, 38.291999, 28.316289, 11.636204, 2.043794])
        } else if year >= 1700 {
            year -= 1700
            return poly(Double(year), [8.118780842, -0.005092142, 0.003336121, -0.0000266484]) / 86400
        } else if year >= 1600 {
            year -= 1600
            return poly(Double(year), [120, -0.9808, -0.01532, 0.000140272128]) / 86400
        } else if year >= 500 {
            year = (year - 1000) / 100
            return poly(Double(year), [1574.2, -556.01, 71.23472, 0.319781, -0.8503463, -0.005050998, 0.0083572073]) / 86400
        } else if year > -500 {
            year /= 100
            return poly(Double(year), [10583.6, -1014.41, 33.78311, -33.78311, -0.1798452, 0.022174192, 0.0090316521]) / 86400
        } else {
            year = (year - 1820) / 100
            return poly(Double(year), [-20, 0, 32]) / 86400
        }
    }

    static func julianCenturies(_ tee: Double) -> Double {
        (tee + ephemerisCorrection(tee) - 730120.5) / 36525
    }

    static func obliquity(_ tee: Double) -> Double {
        angle(23, 26, 21.448) + poly(julianCenturies(tee), [0.0, -46.8150 / 3600.0, -0.00059 / 3600.0, 0.001813 / 3600.0])
    }

    static func declination(_ tee: Double, _ beta: Double, _ lambda: Double) -> Double {
        let eps = obliquity(tee)
        return arcsinDegrees(sinDegrees(beta) * cosDegrees(eps) + cosDegrees(beta) * sinDegrees(eps) * sinDegrees(lambda))
    }

    static func aberration(_ tee: Double) -> Double {
        let c = julianCenturies(tee)
        return 0.0000974 * cosDegrees(177.63 + 35999.01848 * c) - 0.005575
    }

    static func nutation(_ tee: Double) -> Double {
        let c = julianCenturies(tee)
        let capA = poly(c, [124.90, -1934.134, 0.002063])
        let capB = poly(c, [201.11, 72001.5377, 0.00057])
        return -0.004778 * sinDegrees(capA) - 0.0003667 * sinDegrees(capB)
    }

    private static let solarCoefficients: [Double] = [
        403406, 195207, 119433, 112392, 3891, 2819, 1721, 660, 350, 334, 314, 268, 242, 234,
        158, 132, 129, 114, 99, 93, 86, 78, 72, 68, 64, 46, 38, 37, 32, 29, 28, 27, 27, 25, 24, 21,
        21, 20, 18, 17, 14, 13, 13, 13, 12, 10, 10, 10, 10,
    ]
    private static let solarMultipliers: [Double] = [
        0.9287892, 35999.1376958, 35999.4089666, 35998.7287385, 71998.20261,
        71998.4403, 36000.35726, 71997.4812, 32964.4678, -19.4410, 445267.1117,
        45036.8840, 3.1008, 22518.4434, -19.9739, 65928.9345, 9038.0293, 3034.7684,
        33718.148, 3034.448, -2280.773, 29929.992, 31556.493, 149.588, 9037.750,
        107997.405, -4444.176, 151.771, 67555.316, 31556.080, -4561.540, 107996.706,
        1221.655, 62894.167, 31437.369, 14578.298, -31931.757, 34777.243, 1221.999,
        62894.511, -4442.039, 107997.909, 119.066, 16859.071, -4.578, 26895.292,
        -39.127, 12297.536, 90073.778,
    ]
    private static let solarAddends: [Double] = [
        270.54861, 340.19128, 63.91854, 331.26220, 317.843, 86.631, 240.052, 310.26,
        247.23, 260.87, 297.82, 343.14, 166.79, 81.53, 3.50, 132.75, 182.95, 162.03,
        29.8, 266.4, 249.2, 157.6, 257.8, 185.1, 69.9, 8.0, 197.1, 250.4, 65.3, 162.7,
        341.5, 291.6, 98.5, 146.7, 110.0, 5.2, 342.6, 230.9, 256.1, 45.3, 242.9, 115.2,
        151.8, 285.3, 53.3, 126.6, 205.7, 85.9, 146.1,
    ]

    static func solarLongitude(_ tee: Double) -> Double {
        let c = julianCenturies(tee)
        var sum = 0.0
        for i in 0..<49 {
            sum += solarCoefficients[i] * sinDegrees(solarAddends[i] + solarMultipliers[i] * c)
        }
        let lambda = 282.7771834 + 36000.76953744 * c + 0.000005729577951308232 * sum
        return mod360(lambda + aberration(tee) + nutation(tee))
    }

    static func precession(_ tee: Double) -> Double {
        let c = julianCenturies(tee)
        let eta = modLisp(poly(c, [0, 47.0029 / 3600.0, -0.03302 / 3600.0, 0.000060 / 3600.0]), 360.0)
        let capP = modLisp(poly(c, [174.876384, -869.8089 / 3600.0, 0.03536 / 3600.0]), 360.0)
        let p = modLisp(poly(c, [0, 5029.0966 / 3600.0, 1.11113 / 3600.0, 0.000006 / 3600.0]), 360.0)
        let arg = arctanDegrees(cosDegrees(eta) * sinDegrees(capP), cosDegrees(capP))
        return modLisp(p + capP - arg, 360.0)
    }

    static func siderealSolarLongitude(_ tee: Double) -> Double {
        modLisp(solarLongitude(tee) - precession(tee) + siderealStart, 360)
    }

    static func siderealZodiac(_ tee: Double) -> Int { _hinduInt32(floor(siderealSolarLongitude(tee) / 30.0)) }

    static func astroCalendarYear(_ tee: Double) -> Int {
        _hinduInt32(((tee - Double(epochYear)) / meanSiderealYear - siderealSolarLongitude(tee) / 360.0).rounded(.toNearestOrAwayFromZero))
    }

    static func universalFromLocal(_ tee: Double, _ longitude: Double) -> Double { tee - longitude / 360 }

    static func localFromApparent(_ tee: Double, _ longitude: Double) -> Double {
        tee - equationOfTime(universalFromLocal(tee, longitude))
    }

    static func sineOffset(_ tee: Double, _ longitude: Double, _ latitude: Double, _ alpha: Double) -> Double {
        let teePrime = universalFromLocal(tee, longitude)
        let delta = declination(teePrime, 0.0, solarLongitude(teePrime))
        return tanDegrees(latitude) * tanDegrees(delta) + (sinDegrees(alpha) / (cosDegrees(delta) * cosDegrees(latitude)))
    }

    static func approxMomentOfDepression(_ tee: Double, _ longitude: Double, _ latitude: Double, _ alpha: Double, _ isEarly: Bool) -> Double {
        let attempt = sineOffset(tee, longitude, latitude, alpha)
        let date = _hinduInt32(floor(tee))
        let alternative: Double
        if isEarly && alpha >= 0.0 {
            alternative = Double(date)
        } else if alpha >= 0.0 {
            alternative = Double(date + 1)
        } else {
            alternative = Double(date) + hr(12)
        }
        let value = attempt > 1 ? sineOffset(alternative, longitude, latitude, alpha) : attempt
        let offset = mod3(arcsinDegrees(value) / 360.0, -hr(12), hr(12))
        if abs(value) <= 1 {
            return localFromApparent(isEarly ? Double(date) + hr(6) - offset : Double(date) + hr(18) + offset, longitude)
        }
        return Double.nan
    }

    static func momentOfDepression(_ approx: Double, _ longitude: Double, _ latitude: Double, _ alpha: Double, _ isEarly: Bool) -> Double {
        var approx = approx
        while true {
            let tee = approxMomentOfDepression(approx, longitude, latitude, alpha, isEarly)
            if tee.isNaN || abs(approx - tee) < 30 { return tee }
            approx = tee
        }
    }

    /// astroHinduSunset: the dusk at depression 0 at the location, in its standard time.
    static func astroSunset(_ date: Int, _ longitude: Double, _ latitude: Double, _ hours: Double) -> Double {
        let result = momentOfDepression(Double(date) + hr(18), longitude, latitude, 0.0, false)
        if result.isNaN { return result }
        return universalFromLocal(result, longitude) + hours
    }

    // MARK: Corrections of the lunisolar calendars

    /// The month start of the purnimanta (Vikram) calendar from the table of the years 1956 to
    /// 2156 (julian days; a month outside 0...11 counts on into the next or previous year), or
    /// nil for an index the table does not hold.
    static func monthStart(year: Int, month: Int) -> Int? {
        let index = (year - monthStartTableLow) * 12 + month
        return monthStartJulianDays.indices.contains(index) ? monthStartJulianDays[index] : nil
    }

    /// The correction of the day number of a lunisolar date at a rata die, and whether its
    /// repeated-day flag is inverted.
    static func offsetEntry(_ rataDie: Int, _ column: Int) -> Int {
        var lo = 0, hi = rataDieOffsets.count / 3 - 1
        while lo <= hi {
            let x = (lo + hi) / 2
            let key = rataDieOffsets[x * 3]
            if key < rataDie {
                lo = x + 1
            } else if key > rataDie {
                hi = x - 1
            } else {
                return rataDieOffsets[x * 3 + column]
            }
        }
        return 0
    }

    static func vikramDayOffset(_ rataDie: Int) -> Int { offsetEntry(rataDie, 1) }
    static func updateRepeatedDay(_ rataDie: Int) -> Int { offsetEntry(rataDie, 2) }

    /// vikramRDOffsets: {rata die, day offset, repeated-day update} triples, sorted.
    private static let rataDieOffsets: [Int] = [
        739132, -1, 1, 739133, 0, 1, 739270, -1, 1, 739271, 0, 1, 739285, 1, 0, 739286, 1, 0, 739301, -1, 1, 739302, -1, 0,
        739303, 0, 1, 739342, 1, 0, 739343, 1, 0, 739389, -1, 1, 739390, -1, 0, 739399, 1, 0, 739465, -1, 1, 739466, 0, 1,
        739508, 1, 0, 739509, 1, 0, 739519, -1, 1, 739520, 0, 1, 739532, 1, 0, 739552, -1, 1, 739553, -1, 0, 739554, -1, 0,
        739555, -1, 0, 739556, -1, 0, 739564, 1, 0, 739565, 1, 0, 739573, -1, 1, 739574, 0, 1, 739605, -1, 1, 739606, 0, 1,
        739614, -1, 0, 739623, 1, 0, 739624, 1, 0, 739625, 1, 0, 739626, 0, 1, 739689, -1, 1, 739690, 0, 1, 739727, 1, 0,
        739742, -1, 1, 739743, 0, 1, 739759, 1, 0, 739760, 1, 0, 739761, 1, 0, 739762, 1, 0, 739763, 0, 1, 739783, 1, 0,
        739806, -1, 0, 739807, -1, 0, 739815, 1, 0, 739816, 1, 0, 739817, 1, 0, 739818, 1, 0, 739819, 1, 0, 739820, 0, 1,
        739838, -1, 0, 739853, -1, 1, 739854, 0, 1, 739861, -1, 0, 739893, 1, 0, 739907, -1, 1, 739908, 0, 1, 739939, -1, 1,
        739940, -1, 0, 739948, 1, 0, 739949, 1, 0, 739950, 1, 0, 739974, 1, 0, 739992, -1, 1, 739993, 0, 1, 739998, -1, 0,
        739999, -1, 0, 740000, -1, 0, 740007, 1, 0, 740008, 1, 0, 740009, 1, 0, 740010, 1, 0, 740011, 1, 0, 740012, 1, 0,
        740013, 0, 1, 740057, -1, 0, 740090, -1, 0, 740112, 1, 0, 740129, -1, 1, 740130, -1, 0, 740131, -1, 0, 740132, 0, 1,
        740134, -1, 0, 740135, -1, 0, 740143, 1, 0, 740144, 1, 0, 740145, 1, 0, 740151, -1, 1, 740152, 0, 1, 740167, 1, 0,
        740185, -1, 1, 740186, -1, 0, 740187, -1, 0, 740188, -1, 0, 740189, -1, 0, 740190, -1, 0, 740191, -1, 0, 740198, 1, 0,
        740199, 1, 0, 740223, -1, 0, 740242, -1, 1, 740243, -1, 0, 740244, -1, 0, 740245, -1, 0, 740278, -1, 0, 740294, -1, 1,
        740295, 0, 1, 740301, 1, 0, 740334, 1, 0, 740335, 1, 0, 740346, -1, 1, 740347, 0, 1, 740359, 1, 0, 740377, -1, 1,
        740378, -1, 0, 740379, -1, 0, 740380, 0, 1, 740382, -1, 0, 740383, -1, 0, 740384, -1, 0, 740391, 1, 0, 740392, 1, 0,
        740393, 1, 0, 740394, 1, 0, 740397, 1, 1, 740398, 1, 0, 740399, 0, 1, 740441, -1, 0, 740442, -1, 0, 740474, -1, 0,
        740528, 1, 0, 740539, -1, 1, 740540, 0, 1, 740551, 1, 0, 740582, 1, 0, 740583, 1, 0, 740595, -1, 1, 740596, 0, 1,
        740607, -1, 0, 740663, -1, 0, 740664, -1, 0, 740668, 0, 0, 740669, 0, 0, 740733, -1, 1, 740734, 0, 1, 740744, 1, 0,
        740764, -1, 1, 740765, -1, 0, 740766, -1, 0, 740767, -1, 0, 740768, -1, 0, 740769, -1, 0, 740776, 1, 0, 740777, 1, 0,
        740778, 1, 0, 740818, -1, 1, 740819, 0, 1, 740825, -1, 0, 740826, -1, 0, 740827, -1, 0, 740834, 1, 0, 740835, 1, 0,
        740836, 1, 0, 740837, 1, 0, 740838, 1, 0, 740839, 1, 0, 740840, 0, 1, 740858, -1, 0, 740881, -1, 0, 740928, -1, 1,
        740929, 0, 1, 740947, -1, 0, 740948, -1, 0, 740949, 0, 1, 740966, 1, 0, 740967, 1, 0, 740982, -1, 1, 740983, -1, 0,
        740984, 0, 1, 740991, -1, 0, 740998, 1, 0, 740999, 1, 0, 741000, 1, 0, 741001, 1, 0, 741002, 1, 0, 741003, 0, 1,
        741023, 1, 0, 741036, -1, 1, 741037, 0, 1, 741048, -1, 0, 741088, 1, 1, 741089, 0, 1, 741129, 1, 0, 741161, 1, 0,
        741162, 1, 0, 741172, -1, 1, 741173, 0, 1, 741186, 1, 0, 741204, -1, 1, 741205, -1, 0, 741206, -1, 0, 741207, -1, 0,
        741208, -1, 0, 741209, -1, 0, 741210, -1, 0, 741211, -1, 0, 741218, 1, 0, 741219, 1, 0, 741242, -1, 0, 741261, -1, 1,
        741262, -1, 0, 741263, -1, 0, 741264, -1, 0, 741265, -1, 0, 741297, -1, 0, 741329, -1, 0, 741337, -1, 1, 741338, 0, 1,
        741351, 1, 0, 741369, -1, 1, 741370, -1, 0, 741371, -1, 0, 741372, -1, 0, 741373, -1, 0, 741374, -1, 0, 741375, -1, 0,
        741383, 1, 0, 741384, 1, 0, 741385, 1, 0, 741390, -1, 1, 741391, 0, 1, 741408, 1, 0, 741433, -1, 0, 741441, 1, 0,
        741442, 1, 0,
    ]

    /// hinduMonthStartJD.
    private static let monthStartJulianDays: [Int] = [
        2414741, 2414770, 2414800, 2414829, 2414858, 2414888, 2414917, 2414946, 2414976, 2415005, 2415035, 2415065,
        2415095, 2415124, 2415154, 2415184, 2415213, 2415242, 2415272, 2415301, 2415330, 2415360, 2415389, 2415419,
        2415449, 2415478, 2415508, 2415538, 2415597, 2415626, 2415656, 2415685, 2415715, 2415744, 2415773, 2415803,
        2415833, 2415862, 2415892, 2415921, 2415951, 2415981, 2416010, 2416040, 2416069, 2416099, 2416128, 2416157,
        2416187, 2416216, 2416246, 2416276, 2416305, 2416335, 2416364, 2416394, 2416424, 2416453, 2416483, 2416512,
        2416542, 2416571, 2416600, 2416659, 2416689, 2416718, 2416748, 2416778, 2416807, 2416837, 2416867, 2416896,
        2416926, 2416955, 2416984, 2417014, 2417043, 2417073, 2417102, 2417132, 2417161, 2417191, 2417221, 2417251,
        2417280, 2417310, 2417339, 2417368, 2417398, 2417427, 2417456, 2417486, 2417516, 2417545, 2417575, 2417605,
        2417635, 2417694, 2417723, 2417752, 2417782, 2417811, 2417840, 2417870, 2417899, 2417929, 2417959, 2417989,
        2418018, 2418048, 2418078, 2418107, 2418136, 2418166, 2418195, 2418224, 2418254, 2418283, 2418313, 2418343,
        2418372, 2418402, 2418432, 2418461, 2418491, 2418550, 2418579, 2418608, 2418638, 2418667, 2418697, 2418727,
        2418756, 2418786, 2418816, 2418845, 2418875, 2418904, 2418934, 2418963, 2418992, 2419022, 2419051, 2419081,
        2419110, 2419140, 2419170, 2419199, 2419229, 2419258, 2419288, 2419318, 2419347, 2419377, 2419406, 2419435,
        2419465, 2419494, 2419524, 2419553, 2419613, 2419642, 2419672, 2419701, 2419731, 2419761, 2419790, 2419820,
        2419849, 2419878, 2419908, 2419937, 2419967, 2419996, 2420026, 2420056, 2420085, 2420115, 2420145, 2420174,
        2420204, 2420233, 2420262, 2420292, 2420321, 2420350, 2420380, 2420410, 2420439, 2420469, 2420499, 2420529,
        2420558, 2420588, 2420646, 2420676, 2420705, 2420734, 2420764, 2420793, 2420823, 2420853, 2420883, 2420912,
        2420942, 2420972, 2421001, 2421030, 2421060, 2421089, 2421118, 2421148, 2421177, 2421207, 2421237, 2421266,
        2421296, 2421326, 2421356, 2421385, 2421414, 2421444, 2421502, 2421532, 2421561, 2421591, 2421620, 2421650,
        2421680, 2421710, 2421739, 2421769, 2421798, 2421828, 2421857, 2421886, 2421916, 2421945, 2421975, 2422004,
        2422034, 2422064, 2422093, 2422123, 2422153, 2422182, 2422212, 2422241, 2422270, 2422300, 2422329, 2422359,
        2422388, 2422418, 2422447, 2422477, 2422507, 2422566, 2422596, 2422625, 2422655, 2422684, 2422713, 2422743,
        2422772, 2422802, 2422831, 2422861, 2422890, 2422920, 2422950, 2422979, 2423009, 2423039, 2423068, 2423098,
        2423127, 2423156, 2423186, 2423215, 2423245, 2423274, 2423304, 2423333, 2423363, 2423393, 2423423, 2423452,
        2423482, 2423511, 2423540, 2423599, 2423628, 2423658, 2423687, 2423717, 2423747, 2423777, 2423806, 2423836,
        2423866, 2423895, 2423924, 2423954, 2423983, 2424012, 2424042, 2424071, 2424101, 2424131, 2424160, 2424190,
        2424220, 2424250, 2424279, 2424308, 2424338, 2424367, 2424396, 2424426, 2424455, 2424485, 2424514, 2424544,
        2424574, 2424633, 2424663, 2424692, 2424722, 2424751, 2424780, 2424810, 2424839, 2424869, 2424898, 2424928,
        2424958, 2424987, 2425017, 2425047, 2425076, 2425106, 2425135, 2425164, 2425194, 2425223, 2425253, 2425282,
        2425312, 2425342, 2425371, 2425401, 2425430, 2425490, 2425519, 2425548, 2425578, 2425607, 2425637, 2425666,
        2425696, 2425725, 2425755, 2425785, 2425814, 2425844, 2425873, 2425903, 2425932, 2425962, 2425991, 2426021,
        2426050, 2426080, 2426109, 2426139, 2426168, 2426198, 2426227, 2426257, 2426287, 2426316, 2426346, 2426375,
        2426405, 2426434, 2426464, 2426493, 2426552, 2426582, 2426611, 2426641, 2426671, 2426700, 2426730, 2426760,
        2426789, 2426818, 2426848, 2426877, 2426906, 2426936, 2426965, 2426995, 2427025, 2427054, 2427084, 2427114,
        2427144, 2427173, 2427202, 2427232, 2427261, 2427290, 2427320, 2427349, 2427379, 2427408, 2427438, 2427468,
        2427498, 2427527, 2427586, 2427616, 2427645, 2427674, 2427704, 2427733, 2427763, 2427792, 2427822, 2427852,
        2427881, 2427911, 2427941, 2427970, 2428000, 2428029, 2428058, 2428088, 2428117, 2428147, 2428176, 2428206,
        2428236, 2428265, 2428295, 2428325, 2428354, 2428384, 2428442, 2428472, 2428501, 2428531, 2428560, 2428590,
        2428619, 2428649, 2428679, 2428708, 2428738, 2428767, 2428797, 2428826, 2428856, 2428885, 2428915, 2428944,
        2428974, 2429003, 2429033, 2429062, 2429092, 2429122, 2429151, 2429181, 2429210, 2429240, 2429269, 2429299,
        2429328, 2429358, 2429387, 2429417, 2429446, 2429505, 2429535, 2429565, 2429594, 2429624, 2429653, 2429683,
        2429712, 2429742, 2429771, 2429800, 2429830, 2429859, 2429889, 2429919, 2429948, 2429978, 2430008, 2430037,
        2430067, 2430096, 2430126, 2430155, 2430184, 2430214, 2430243, 2430273, 2430302, 2430332, 2430362, 2430392,
        2430421, 2430451, 2430480, 2430539, 2430568, 2430598, 2430627, 2430657, 2430686, 2430716, 2430746, 2430775,
        2430805, 2430835, 2430864, 2430894, 2430923, 2430952, 2430982, 2431011, 2431041, 2431070, 2431100, 2431130,
        2431159, 2431189, 2431219, 2431248, 2431278, 2431307, 2431336, 2431366, 2431395, 2431424, 2431454, 2431484,
        2431513, 2431573, 2431602, 2431632, 2431662, 2431691, 2431720, 2431750, 2431779, 2431809, 2431838, 2431868,
        2431897, 2431927, 2431956, 2431986, 2432016, 2432045, 2432075, 2432104, 2432134, 2432163, 2432193, 2432222,
        2432252, 2432281, 2432311, 2432340, 2432370, 2432429, 2432459, 2432488, 2432518, 2432547, 2432577, 2432606,
        2432636, 2432665, 2432694, 2432724, 2432753, 2432783, 2432813, 2432842, 2432872, 2432902, 2432931, 2432961,
        2432990, 2433020, 2433049, 2433078, 2433108, 2433137, 2433167, 2433196, 2433226, 2433256, 2433286, 2433315,
        2433345, 2433374, 2433404, 2433433, 2433492, 2433521, 2433551, 2433580, 2433610, 2433640, 2433669, 2433699,
        2433729, 2433758, 2433788, 2433817, 2433846, 2433876, 2433905, 2433934, 2433964, 2433994, 2434024, 2434053,
        2434083, 2434113, 2434142, 2434172, 2434201, 2434230, 2434260, 2434289, 2434318, 2434348, 2434378, 2434407,
        2434437, 2434467, 2434526, 2434556, 2434585, 2434614, 2434644, 2434673, 2434702, 2434732, 2434762, 2434791,
        2434821, 2434851, 2434880, 2434910, 2434939, 2434969, 2434998, 2435028, 2435057, 2435087, 2435116, 2435145,
        2435175, 2435205, 2435234, 2435264, 2435294, 2435323, 2435382, 2435412, 2435441, 2435471, 2435500, 2435529,
        2435559, 2435589, 2435618, 2435648, 2435677, 2435707, 2435736, 2435766, 2435796, 2435825, 2435855, 2435884,
        2435914, 2435943, 2435972, 2436002, 2436031, 2436061, 2436091, 2436120, 2436150, 2436180, 2436209, 2436239,
        2436268, 2436298, 2436327, 2436356, 2436386, 2436445, 2436474, 2436504, 2436534, 2436563, 2436593, 2436623,
        2436652, 2436682, 2436711, 2436740, 2436770, 2436799, 2436828, 2436858, 2436888, 2436918, 2436947, 2436977,
        2437007, 2437036, 2437066, 2437095, 2437124, 2437154, 2437183, 2437212, 2437242, 2437272, 2437301, 2437331,
        2437361, 2437391, 2437420, 2437479, 2437508, 2437538, 2437567, 2437596, 2437626, 2437655, 2437685, 2437715,
        2437745, 2437774, 2437804, 2437834, 2437863, 2437892, 2437922, 2437951, 2437980, 2438010, 2438039, 2438069,
        2438099, 2438128, 2438158, 2438188, 2438217, 2438247, 2438276, 2438335, 2438364, 2438394, 2438394, 2438423,
        2438453, 2438512, 2438542, 2438571, 2438601, 2438631, 2438660, 2438690, 2438719, 2438749, 2438778, 2438807,
        2438837, 2438866, 2438896, 2438925, 2438955, 2438985, 2439014, 2439044, 2439074, 2439103, 2439133, 2439162,
        2439192, 2439221, 2439250, 2439280, 2439309, 2439368, 2439398, 2439428, 2439457, 2439487, 2439517, 2439546,
        2439576, 2439605, 2439634, 2439664, 2439693, 2439723, 2439752, 2439782, 2439811, 2439841, 2439871, 2439901,
        2439930, 2439960, 2439989, 2440018, 2440048, 2440077, 2440106, 2440136, 2440166, 2440195, 2440225, 2440255,
        2440285, 2440314, 2440344, 2440373, 2440432, 2440461, 2440490, 2440520, 2440549, 2440579, 2440609, 2440639,
        2440668, 2440698, 2440728, 2440757, 2440786, 2440816, 2440845, 2440874, 2440904, 2440933, 2440963, 2440993,
        2441022, 2441052, 2441082, 2441111, 2441141, 2441170, 2441200, 2441229, 2441258, 2441288, 2441317, 2441347,
        2441376, 2441406, 2441465, 2441495, 2441525, 2441554, 2441584, 2441613, 2441642, 2441672, 2441701, 2441731,
        2441760, 2441790, 2441820, 2441849, 2441879, 2441908, 2441938, 2441968, 2441997, 2442027, 2442056, 2442085,
        2442115, 2442144, 2442174, 2442203, 2442233, 2442263, 2442322, 2442351, 2442381, 2442411, 2442440, 2442469,
        2442499, 2442528, 2442558, 2442587, 2442617, 2442646, 2442676, 2442705, 2442735, 2442765, 2442795, 2442824,
        2442854, 2442883, 2442912, 2442942, 2442971, 2443000, 2443030, 2443060, 2443089, 2443119, 2443149, 2443179,
        2443208, 2443238, 2443267, 2443296, 2443355, 2443384, 2443414, 2443443, 2443473, 2443503, 2443533, 2443562,
        2443592, 2443622, 2443651, 2443680, 2443710, 2443739, 2443768, 2443798, 2443827, 2443857, 2443887, 2443916,
        2443946, 2443976, 2444006, 2444035, 2444064, 2444094, 2444123, 2444152, 2444182, 2444211, 2444241, 2444270,
        2444300, 2444330, 2444360, 2444419, 2444448, 2444478, 2444507, 2444536, 2444566, 2444595, 2444625, 2444654,
        2444684, 2444714, 2444743, 2444773, 2444803, 2444832, 2444862, 2444891, 2444920, 2444950, 2444979, 2445009,
        2445038, 2445068, 2445097, 2445127, 2445157, 2445186, 2445216, 2445275, 2445304, 2445334, 2445363, 2445363,
        2445422, 2445452, 2445481, 2445511, 2445540, 2445570, 2445600, 2445629, 2445659, 2445689, 2445718, 2445747,
        2445777, 2445806, 2445836, 2445865, 2445895, 2445924, 2445954, 2445983, 2446013, 2446043, 2446073, 2446102,
        2446132, 2446161, 2446190, 2446220, 2446249, 2446308, 2446337, 2446367, 2446397, 2446427, 2446456, 2446486,
        2446516, 2446545, 2446574, 2446604, 2446633, 2446662, 2446692, 2446721, 2446751, 2446781, 2446810, 2446840,
        2446870, 2446900, 2446929, 2446958, 2446988, 2447017, 2447046, 2447076, 2447105, 2447135, 2447164, 2447194,
        2447224, 2447254, 2447283, 2447342, 2447372, 2447401, 2447430, 2447460, 2447489, 2447519, 2447548, 2447578,
        2447608, 2447637, 2447667, 2447697, 2447726, 2447756, 2447785, 2447814, 2447844, 2447873, 2447903, 2447932,
        2447962, 2447991, 2448021, 2448051, 2448080, 2448110, 2448140, 2448169, 2448198, 2448228, 2448257, 2448287,
        2448316, 2448346, 2448405, 2448434, 2448464, 2448494, 2448523, 2448553, 2448582, 2448612, 2448641, 2448671,
        2448700, 2448730, 2448759, 2448789, 2448818, 2448848, 2448877, 2448907, 2448937, 2448966, 2448996, 2449025,
        2449055, 2449084, 2449114, 2449143, 2449172, 2449202, 2449261, 2449291, 2449321, 2449350, 2449380, 2449410,
        2449439, 2449468, 2449498, 2449527, 2449556, 2449586, 2449615, 2449645, 2449675, 2449704, 2449734, 2449764,
        2449794, 2449823, 2449852, 2449882, 2449911, 2449940, 2449970, 2449999, 2450029, 2450058, 2450088, 2450118,
        2450148, 2450177, 2450207, 2450236, 2450295, 2450324, 2450354, 2450383, 2450413, 2450442, 2450472, 2450502,
        2450531, 2450561, 2450591, 2450620, 2450650, 2450679, 2450708, 2450738, 2450767, 2450797, 2450826, 2450856,
        2450886, 2450915, 2450945, 2450975, 2451004, 2451034, 2451063, 2451092, 2451122, 2451151, 2451181, 2451210,
        2451240, 2451269, 2451299, 2451358, 2451388, 2451417, 2451447, 2451476, 2451506, 2451535, 2451565, 2451594,
        2451624, 2451653, 2451683, 2451712, 2451742, 2451771, 2451801, 2451831, 2451860, 2451890, 2451919, 2451949,
        2451978, 2452008, 2452037, 2452067, 2452096, 2452126, 2452155, 2452215, 2452244, 2452274, 2452303, 2452333,
        2452362, 2452392, 2452421, 2452450, 2452480, 2452509, 2452539, 2452569, 2452598, 2452628, 2452658, 2452687,
        2452717, 2452746, 2452776, 2452805, 2452834, 2452864, 2452893, 2452923, 2452952, 2452982, 2453012, 2453042,
        2453071, 2453101, 2453130, 2453160, 2453189, 2453248, 2453277, 2453307, 2453336, 2453366, 2453396, 2453425,
        2453455, 2453485, 2453514, 2453544, 2453573, 2453602, 2453632, 2453661, 2453690, 2453720, 2453750, 2453780,
        2453809, 2453839, 2453869, 2453898, 2453928, 2453957, 2453986, 2454016, 2454045, 2454074, 2454104, 2454134,
        2454163, 2454193, 2454223, 2454282, 2454312, 2454341, 2454370, 2454400, 2454429, 2454459, 2454488, 2454518,
        2454547, 2454577, 2454606, 2454636, 2454666, 2454695, 2454725, 2454754, 2454784, 2454813, 2454843, 2454872,
        2454902, 2454931, 2454961, 2454990, 2455020, 2455049, 2455079, 2455109, 2455138, 2455168, 2455197, 2455227,
        2455256, 2455286, 2455344, 2455374, 2455403, 2455433, 2455463, 2455492, 2455522, 2455552, 2455581, 2455611,
        2455640, 2455670, 2455699, 2455728, 2455758, 2455787, 2455817, 2455846, 2455876, 2455906, 2455936, 2455965,
        2455995, 2456024, 2456054, 2456083, 2456112, 2456142, 2456201, 2456230, 2456260, 2456290, 2456319, 2456349,
        2456379, 2456408, 2456438, 2456467, 2456496, 2456526, 2456555, 2456584, 2456614, 2456644, 2456674, 2456703,
        2456733, 2456763, 2456792, 2456822, 2456851, 2456880, 2456910, 2456939, 2456968, 2456998, 2457028, 2457057,
        2457087, 2457117, 2457146, 2457176, 2457235, 2457264, 2457294, 2457323, 2457352, 2457382, 2457411, 2457441,
        2457471, 2457501, 2457530, 2457560, 2457589, 2457619, 2457648, 2457678, 2457707, 2457736, 2457766, 2457795,
        2457825, 2457855, 2457884, 2457914, 2457943, 2457973, 2458003, 2458032, 2458062, 2458091, 2458121, 2458150,
        2458179, 2458209, 2458238, 2458298, 2458327, 2458357, 2458386, 2458416, 2458446, 2458475, 2458505, 2458534,
        2458564, 2458593, 2458622, 2458652, 2458681, 2458711, 2458740, 2458770, 2458800, 2458830, 2458859, 2458889,
        2458918, 2458948, 2458977, 2459006, 2459036, 2459065, 2459095, 2459154, 2459184, 2459213, 2459243, 2459273,
        2459302, 2459332, 2459361, 2459390, 2459420, 2459449, 2459478, 2459508, 2459538, 2459567, 2459597, 2459627,
        2459657, 2459686, 2459716, 2459745, 2459774, 2459804, 2459833, 2459862, 2459892, 2459922, 2459951, 2459981,
        2460011, 2460041, 2460070, 2460100, 2460129, 2460188, 2460217, 2460246, 2460276, 2460305, 2460335, 2460365,
        2460395, 2460424, 2460454, 2460484, 2460513, 2460542, 2460572, 2460601, 2460630, 2460660, 2460689, 2460719,
        2460749, 2460778, 2460808, 2460838, 2460867, 2460897, 2460926, 2460956, 2460985, 2461014, 2461044, 2461073,
        2461103, 2461133, 2461162, 2461221, 2461251, 2461281, 2461310, 2461340, 2461369, 2461398, 2461428, 2461457,
        2461487, 2461516, 2461546, 2461575, 2461605, 2461635, 2461664, 2461694, 2461724, 2461753, 2461783, 2461812,
        2461841, 2461871, 2461900, 2461930, 2461959, 2461989, 2462018, 2462048, 2462107, 2462137, 2462137, 2462167,
        2462196, 2462255, 2462284, 2462314, 2462343, 2462373, 2462402, 2462432, 2462461, 2462491, 2462521, 2462551,
        2462580, 2462610, 2462639, 2462668, 2462698, 2462727, 2462756, 2462786, 2462816, 2462845, 2462875, 2462905,
        2462935, 2462964, 2462994, 2463023, 2463052, 2463082, 2463140, 2463170, 2463199, 2463229, 2463259, 2463289,
        2463318, 2463348, 2463378, 2463407, 2463436, 2463466, 2463495, 2463524, 2463554, 2463583, 2463613, 2463643,
        2463672, 2463702, 2463732, 2463761, 2463791, 2463820, 2463850, 2463879, 2463908, 2463938, 2463967, 2463997,
        2464026, 2464056, 2464086, 2464115, 2464175, 2464204, 2464234, 2464263, 2464292, 2464322, 2464351, 2464381,
        2464410, 2464440, 2464470, 2464499, 2464529, 2464558, 2464588, 2464618, 2464647, 2464676, 2464706, 2464735,
        2464765, 2464794, 2464824, 2464853, 2464883, 2464912, 2464942, 2464972, 2465001, 2465031, 2465061, 2465090,
        2465119, 2465149, 2465178, 2465237, 2465267, 2465296, 2465326, 2465355, 2465385, 2465415, 2465445, 2465474,
        2465504, 2465533, 2465562, 2465592, 2465621, 2465650, 2465680, 2465710, 2465739, 2465769, 2465799, 2465829,
        2465858, 2465888, 2465917, 2465946, 2465976, 2466005, 2466034, 2466093, 2466123, 2466153, 2466183, 2466212,
        2466242, 2466272, 2466301, 2466330, 2466360, 2466389, 2466418, 2466448, 2466477, 2466507, 2466537, 2466566,
        2466596, 2466626, 2466655, 2466685, 2466714, 2466744, 2466773, 2466802, 2466832, 2466861, 2466891, 2466920,
        2466950, 2466980, 2467010, 2467039, 2467098, 2467128, 2467157, 2467186, 2467216, 2467245, 2467275, 2467304,
        2467334, 2467364, 2467393, 2467423, 2467453, 2467482, 2467512, 2467541, 2467570, 2467600, 2467629, 2467659,
        2467688, 2467718, 2467747, 2467777, 2467807, 2467836, 2467866, 2467895, 2467925, 2467954, 2467984, 2468013,
        2468043, 2468072, 2468102, 2468161, 2468190, 2468220, 2468250, 2468279, 2468309, 2468338, 2468368, 2468397,
        2468427, 2468456, 2468486, 2468515, 2468544, 2468574, 2468604, 2468633, 2468663, 2468693, 2468722, 2468752,
        2468782, 2468811, 2468840, 2468870, 2468899, 2468928, 2468958, 2468987, 2469017, 2469077, 2469077, 2469106,
        2469166, 2469195, 2469224, 2469254, 2469283, 2469312, 2469342, 2469371, 2469401, 2469431, 2469460, 2469490,
        2469520, 2469550, 2469579, 2469608, 2469638, 2469667, 2469696, 2469726, 2469755, 2469785, 2469814, 2469844,
        2469874, 2469904, 2469933, 2469963, 2469992, 2470051, 2470080, 2470110, 2470139, 2470169, 2470198, 2470228,
        2470258, 2470287, 2470317, 2470347, 2470376, 2470406, 2470435, 2470464, 2470494, 2470523, 2470553, 2470582,
        2470612, 2470641, 2470671, 2470701, 2470730, 2470760, 2470789, 2470819, 2470848, 2470878, 2470907, 2470937,
        2470966, 2470996, 2471025, 2471055, 2471114, 2471144, 2471173, 2471203, 2471232, 2471262, 2471291, 2471321,
        2471350, 2471380, 2471409, 2471439, 2471468, 2471498, 2471527, 2471557, 2471587, 2471616, 2471646, 2471675,
        2471705, 2471734, 2471764, 2471793, 2471822, 2471852, 2471881, 2471911, 2471941, 2471971, 2472000, 2472030,
        2472059, 2472089, 2472148, 2472177, 2472206, 2472236, 2472265, 2472295, 2472325, 2472354, 2472384, 2472414,
        2472443, 2472473, 2472502, 2472532, 2472561, 2472590, 2472620, 2472649, 2472679, 2472708, 2472738, 2472768,
        2472798, 2472827, 2472857, 2472886, 2472916, 2472945, 2473004, 2473033, 2473063, 2473092, 2473122, 2473152,
        2473181, 2473211, 2473241, 2473270, 2473300, 2473329, 2473358, 2473388, 2473417, 2473447, 2473476, 2473506,
        2473535, 2473565, 2473595, 2473624, 2473654, 2473684, 2473713, 2473742, 2473772, 2473801, 2473831, 2473860,
        2473890, 2473919, 2473949, 2473979, 2474038, 2474067, 2474097, 2474126, 2474156, 2474185, 2474215, 2474244,
        2474274, 2474303, 2474333, 2474362, 2474392, 2474421, 2474451, 2474481, 2474510, 2474540, 2474569, 2474599,
        2474628, 2474658, 2474687, 2474716, 2474746, 2474776, 2474805, 2474835, 2474865, 2474894, 2474924, 2474953,
        2474983, 2475012, 2475042, 2475100, 2475130, 2475159, 2475189, 2475219, 2475248, 2475278, 2475308, 2475337,
        2475367, 2475396, 2475426, 2475455, 2475484, 2475514, 2475543, 2475573, 2475602, 2475632, 2475662, 2475692,
        2475721, 2475751, 2475780, 2475810, 2475839, 2475868, 2475898, 2475927, 2475957, 2475986, 2476016, 2476046,
        2476105, 2476135, 2476164, 2476194, 2476223, 2476252, 2476282, 2476311, 2476340, 2476370, 2476400, 2476429,
        2476459, 2476489, 2476519, 2476548, 2476578, 2476607, 2476636, 2476666, 2476695, 2476724, 2476754, 2476784,
        2476813, 2476843, 2476873, 2476902, 2476932, 2476991, 2477020, 2477050, 2477079, 2477108, 2477138, 2477168,
        2477197, 2477227, 2477256, 2477286, 2477316, 2477345, 2477375, 2477404, 2477434, 2477463, 2477493, 2477522,
        2477551, 2477581, 2477611, 2477640, 2477670, 2477699, 2477729, 2477759, 2477788, 2477818, 2477847, 2477877,
        2477906, 2477936, 2477965, 2477994, 2478053, 2478083, 2478113, 2478142, 2478172, 2478202, 2478231, 2478261,
        2478290, 2478320, 2478349, 2478378, 2478408, 2478437, 2478467, 2478496, 2478526, 2478556, 2478586, 2478615,
        2478645, 2478674, 2478704, 2478733, 2478762, 2478792, 2478821, 2478851, 2478880, 2478910, 2478940, 2478969,
        2478999, 2479029, 2479088, 2479117, 2479146, 2479176, 2479205, 2479234, 2479264, 2479294, 2479323, 2479353,
        2479383, 2479413, 2479442, 2479472, 2479501, 2479530, 2479560, 2479589, 2479618, 2479648, 2479678, 2479707,
        2479737, 2479767, 2479796, 2479826, 2479856, 2479885, 2479944, 2479973, 2480002, 2480032, 2480061, 2480091,
        2480121, 2480150, 2480180, 2480210, 2480239, 2480269, 2480298, 2480328, 2480357, 2480386, 2480416, 2480445,
        2480475, 2480505, 2480534, 2480564, 2480593, 2480623, 2480653, 2480682, 2480712, 2480741, 2480771, 2480800,
        2480829, 2480859, 2480888, 2480918, 2480977, 2481007, 2481036, 2481066, 2481096, 2481125, 2481155, 2481184,
        2481213, 2481243, 2481272, 2481302, 2481331, 2481361, 2481390, 2481420, 2481450, 2481480, 2481509, 2481539,
        2481568, 2481598, 2481627, 2481656, 2481686, 2481715, 2481745, 2481774, 2481804, 2481834, 2481863, 2481893,
        2481923, 2481952, 2481982, 2482040, 2482070, 2482099, 2482128, 2482158, 2482188, 2482217, 2482247, 2482277,
        2482307, 2482336, 2482366, 2482395, 2482424, 2482454, 2482483, 2482512, 2482542, 2482571, 2482601, 2482631,
        2482661, 2482691, 2482720, 2482750, 2482779, 2482808, 2482838, 2482867, 2482926, 2482926, 2482955, 2482985,
        2483044, 2483074, 2483104, 2483133, 2483163, 2483192, 2483222, 2483251, 2483280, 2483310, 2483339, 2483369,
        2483399, 2483428, 2483458, 2483488, 2483517, 2483547, 2483576, 2483606, 2483635, 2483664, 2483694, 2483723,
        2483753, 2483782, 2483812, 2483842, 2483871, 2483931, 2483960, 2483990, 2484019, 2484048, 2484078, 2484107,
        2484137, 2484166, 2484196, 2484225, 2484255, 2484285, 2484314, 2484344, 2484374, 2484403, 2484433, 2484462,
        2484491, 2484521, 2484550, 2484580, 2484609, 2484639, 2484668, 2484698, 2484728, 2484757, 2484787, 2484817,
        2484846, 2484876, 2484905, 2484934, 2484993, 2485022, 2485052, 2485082, 2485111, 2485141, 2485171, 2485201,
        2485230, 2485260, 2485289, 2485318, 2485348, 2485377, 2485406, 2485436, 2485465, 2485495, 2485525, 2485555,
        2485585, 2485614, 2485644, 2485673, 2485702, 2485732, 2485761, 2485790, 2485820, 2485849, 2485879, 2485909,
        2485939, 2485968, 2486028, 2486057, 2486086, 2486116, 2486145, 2486174, 2486204, 2486233, 2486263, 2486293,
        2486322, 2486352, 2486382, 2486411, 2486441, 2486470, 2486500, 2486529, 2486558, 2486588, 2486617, 2486647,
        2486676, 2486706, 2486736, 2486765, 2486795, 2486825, 2486884, 2486913, 2486942, 2486972, 2487001, 2487031,
        2487060, 2487090, 2487119, 2487149, 2487179, 2487208, 2487238, 2487268, 2487297, 2487326, 2487356, 2487385,
        2487415, 2487444, 2487474, 2487503, 2487533, 2487562, 2487592, 2487622, 2487651, 2487681, 2487711, 2487740,
        2487769, 2487799, 2487828, 2487858, 2487917, 2487946, 2487976, 2488005, 2488035, 2488065, 2488095, 2488124,
    ]
}
