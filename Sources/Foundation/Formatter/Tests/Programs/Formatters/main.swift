// SPDX-License-Identifier: Apache-2.0
// The program Formatters: coding entry points on the Nashi target and what the probes of
// Foundation/ISO8601DateFormatter do not observe (docs/spec/Foundation/ISO8601DateFormatter.md,
// "Not probed" and "Ended the process"): every option set the formatter takes, instants and
// zones the oracle did not record, and the choices recorded as unobserved. Without an argument
// it prints one line for every check that fails and, last, the number of checks made, which the
// test states. With an argument it reaches the call the argument names and must not come back.

import Foundation
import ObjectiveC

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: @autoclosure () -> String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what())")
    }
}

typealias Options = ISO8601DateFormatter.Options

let singles: [Options] = [.withYear, .withMonth, .withWeekOfYear, .withDay, .withTime, .withTimeZone,
                          .withSpaceBetweenDateAndTime, .withDashSeparatorInDate, .withColonSeparatorInTime,
                          .withColonSeparatorInTimeZone, .withFractionalSeconds]

/// Every option set made of the named options: each subset of the eleven single options.
let everySet: [Options] = (0..<(1 << singles.count)).map { mask in
    var options: Options = []
    for (i, single) in singles.enumerated() where mask & (1 << i) != 0 {
        options.insert(single)
    }
    return options
}

/// A sequence of numbers that is the same in every run.
struct Numbers {
    var state: UInt64 = 0x9E37_79B9_7F4A_7C15
    mutating func next(_ bound: Int) -> Int {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Int((state >> 33) % UInt64(bound))
    }
}

if CommandLine.arguments.count > 1 {
    let formatter = ISO8601DateFormatter()
    switch CommandLine.arguments[1] {
    case "unlisted-bit-3": formatter.formatOptions = Options(rawValue: 1 << 3)
    case "unlisted-bit-20": formatter.formatOptions = [.withInternetDateTime, Options(rawValue: 1 << 20)]
    case "init-coder": _ = ISO8601DateFormatter(coder: NSCoder())
    case "encode-with": formatter.encode(with: NSCoder())
    case "formatter-init-coder": _ = Formatter(coder: NSCoder())
    case "formatter-encode-with": Formatter().encode(with: NSCoder())
    case "number-too-long", "number-past-end", "number-range-overflow",
         "number-negative-start", "number-negative-length":
        var range: NSRange
        switch CommandLine.arguments[1] {
        case "number-negative-start": range = NSRange(location: -1, length: 1)
        case "number-negative-length": range = NSRange(location: 0, length: -1)
        case "number-past-end": range = NSRange(location: 6, length: 4)
        case "number-range-overflow": range = NSRange(location: 1, length: Int.max)
        default: range = NSRange(location: 1, length: 4)
        }
        try? NumberFormatter().getObjectValue(nil, for: "4567", range: &range)
    case "formatter-copy": _ = Formatter().copy()
    default: break
    }
    print("returned")
    exit(1)
}

// NumberFormatter.md, coding_round_trip, coding_round_trip_symbols and Not probed.
do {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minimumFractionDigits = 2
    f.maximumFractionDigits = 2
    f.negativePrefix = "debit "
    f.groupingSeparator = "_"
    f.multiplier = 2
    f.textAttributesForZero = ["label": "none"]
    let data = try NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false)
    let decoder = try NSKeyedUnarchiver(forReadingFrom: data)
    decoder.requiresSecureCoding = false
    let copy = decoder.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NumberFormatter
    check(decoder.error == nil, "archive decoding failed")
    check(copy != nil && copy !== f, "formatter was not reconstructed")
    check(copy?.locale.identifier == "en_US", "locale")
    check(copy?.numberStyle == .decimal, "style")
    check(copy?.textAttributesForZero?["label"] as? String == "none", "text attributes")
    check(copy?.string(from: -750) == "debit 1_500.00", "overrides after decoding")
    copy?.locale = Locale(identifier: "de_DE")
    check(copy?.string(from: -750) == "debit 1_500,00", "locale defaults after decoding")
    check(f.decimalSeparator == ".", "original changed")

    let writer = NSKeyedArchiver(requiringSecureCoding: false)
    f.encode(with: writer)
    let reader = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
    reader.requiresSecureCoding = false
    let decoded = NumberFormatter(coder: reader)
    check(decoded?.negativePrefix == "debit ", "direct coding")
    check(decoded?.maximumFractionDigits == 2, "direct digit coding")
    check(decoded?.multiplier?.intValue == 2, "direct multiplier coding")
    check((try? NSKeyedUnarchiver(forReadingFrom: Data())) == nil, "accepted empty archive")
    check((try? NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: true)) == nil,
          "secure coding accepted a NumberFormatter")
}

// NumberFormatter.md, Combined settings and Not probed on the target.
// A copy and a decoded formatter need both sides of the pattern assignment.
do {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.minimumFractionDigits = 4
    f.positiveFormat = "0.#"
    f.maximumFractionDigits = 5
    let data = try NSKeyedArchiver.archivedData(withRootObject: f, requiringSecureCoding: false)
    let reader = try NSKeyedUnarchiver(forReadingFrom: data)
    reader.requiresSecureCoding = false
    let decoded = reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NumberFormatter
    for copy in [f.copy() as? NumberFormatter, decoded] {
        check(copy?.minimumFractionDigits == 4 && copy?.maximumFractionDigits == 5, "digit overrides lost")
        check(copy?.string(from: 8.125) == "8.125", "pattern and later maximum")
        copy?.positiveFormat = nil
        check(copy?.string(from: 8.125) == "8.1250", "earlier minimum after clearing pattern")
    }
    check(f.string(from: 8.125) == "8.125", "clearing a copy changed the original pattern")
}

// Releasing a text attribute can call back into the same formatter.
do {
    final class Attribute {
        let onRelease: () -> Void
        init(_ onRelease: @escaping () -> Void) { self.onRelease = onRelease }
        deinit { onRelease() }
    }

    let properties: [ReferenceWritableKeyPath<NumberFormatter, [String: Any]?>] = [
        \.textAttributesForNegativeValues, \.textAttributesForPositiveValues,
        \.textAttributesForZero, \.textAttributesForNil, \.textAttributesForNotANumber,
        \.textAttributesForPositiveInfinity, \.textAttributesForNegativeInfinity,
    ]
    for property in properties {
        let f = NumberFormatter()
        f[keyPath: property] = ["value": Attribute {
            f.nilSymbol = f[keyPath: property]?["label"] as? String ?? "missing"
        }]
        f[keyPath: property] = ["label": "replacement", "value": Attribute {
            f.nilSymbol = f[keyPath: property] == nil ? "cleared" : "present"
        }]
        check(f.nilSymbol == "replacement", "reentrant replacement of \(property)")
        f[keyPath: property] = nil
        check(f.nilSymbol == "cleared", "reentrant removal of \(property)")
    }
}

// Bounded checks of the choices under "Not probed" in NumberFormatter.md.
do {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = Int(Int32.max) + 1
    check(f.maximumFractionDigits == Int(Int32.max) + 1, "wide fraction limit")
    f.maximumFractionDigits = 3
    f.multiplier = NSNumber(value: Double.infinity)
    check(f.number(from: "7")?.doubleValue == 0, "infinite multiplier")
    check(f.string(from: NSNumber(value: UInt64.max)) == "170,141,183,460,469,231,731,687,303,715,884,105,727",
          "unsigned scaling saturates at Int128.max")
    check(f.string(from: NSNumber(value: Double.infinity)) == "+∞", "infinite input")
    check(f.string(from: NSNumber(value: 0.25)) == "∞", "positive floating scaling")
    check(f.string(from: NSNumber(value: -0.25)) == "-∞", "floating scaling")
    check(f.string(from: NSNumber(value: 0.0)) == "NaN", "zero times infinity")
    f.multiplier = NSNumber(value: -Double.infinity)
    check(f.string(from: NSNumber(value: UInt64.max)) == "-170,141,183,460,469,231,731,687,303,715,884,105,728",
          "unsigned scaling saturates at Int128.min")
    f.multiplier = NSNumber(value: Double.nan)
    check(f.number(from: "7") == nil, "NaN multiplier")
    check(f.string(from: NSNumber(value: UInt64.max)) == "0", "unsigned scaling by NaN")
    check(f.string(from: NSNumber(value: -0.25)) == "NaN", "floating scaling by NaN")
    f.multiplier = nil
    // Empty ranges inside the string or at its end fail without terminating.
    for empty in [NSRange(location: 0, length: 0), NSRange(location: 4, length: 0)] {
        var range = empty
        var code: Int?
        do {
            try f.getObjectValue(nil, for: "4567", range: &range)
        } catch {
            code = (error as NSError).code
        }
        check(code == 2048 && range == empty, "empty range at \(empty.location)")
    }
}

// NumberFormatter.md, large decimal currency amounts. Keep the fractional
// digits beyond Double precision through the choice of sign and affixes.
do {
    let positive = NSDecimalNumber(string: "9007199254740993.012567")
    let negative = NSDecimalNumber(string: "-9007199254740993.012567")
    let digits = "9,007,199,254,740,993.012567"
    let plural = "9,007,199,254,740,993.01 US dollars"
    let cases: [(NumberFormatter.Style, String, String)] = [
        (.currency, "$" + digits, "-$" + digits),
        (.currencyAccounting, "$" + digits, "($" + digits + ")"),
        (.currencyISOCode, "USD\u{a0}" + digits, "-USD\u{a0}" + digits),
        (.currencyPlural, plural, "-" + plural),
    ]
    for (style, credit, debit) in cases {
        let f = NumberFormatter()
        f.locale = Locale(identifier: "en_US")
        f.numberStyle = style
        f.maximumFractionDigits = 6
        check(f.string(from: positive) == credit, "positive decimal in \(style)")
        check(f.string(from: negative) == debit, "negative decimal in \(style)")
    }
}

// NumberFormatter.md, combo_string_from_decimal_number_percent_de_DE.
do {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "de_DE")
    f.numberStyle = .percent
    f.maximumFractionDigits = 12
    let amount = NSDecimalNumber(string: "0.123456789012345")
    check(f.string(from: amount) == "12,345678901234\u{a0}%", "exact decimal percent rounding")
}

// NumberFormatter.md, Core Foundation scaling and decimal parsing.
do {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.maximumFractionDigits = 4
    let amount = NSDecimalNumber(string: "-9007199254740993.0125")
    check(f.string(from: amount) == "-9,007,199,254,740,993.0125", "exact decimal digits")
    f.numberStyle = .currencyAccounting
    f.multiplier = 3
    check(f.string(from: amount) == "($27,021,597,764,222,979.0375)", "scaled decimal digits")
    f.numberStyle = .decimal
    check(f.string(from: NSNumber(value: UInt64(1) << 63)) == "27,670,116,110,564,327,424",
          "finite scaling beyond UInt64")
}

do {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    f.multiplier = 1
    let wide = 9_007_199_254_740_993
    check(f.string(from: NSNumber(value: wide)) == "9,007,199,254,740,993", "identity scaling")
    check(f.number(from: String(wide))?.stringValue == String(wide), "integer parse with identity scaling")
    check(f.string(from: NSNumber(value: UInt64.max)) == "18,446,744,073,709,551,615", "unsigned identity scaling")
    f.multiplier = 2
    check(f.number(from: String(wide * 2))?.stringValue == String(wide), "exact quotient")
    f.maximum = NSNumber(value: wide - 1)
    check(f.number(from: String(wide * 2)) == nil, "exact bound after division")
    f.maximum = nil
    f.multiplier = -1
    let wrapped = f.number(from: String(Int64.min))
    check(wrapped?.doubleValue == Double(Int64.min) && wrapped?.stringValue == String(Int64.min),
          "signed quotient overflow with floating fallback enabled")
    check(f.number(from: String(Int64.min + 1))?.int64Value == Int64.max, "largest exact quotient")
    f.multiplier = -1.5
    check(f.string(from: 3.0) == "-6" && f.number(from: "6")?.intValue == -4, "signed fractional multiplier")
    f.multiplier = nil
    f.numberStyle = .percent
    check(f.number(from: String(wide * 100) + "%")?.stringValue == String(wide), "pattern scaling")
    f.maximumFractionDigits = 10
    check(f.string(from: NSNumber(value: Float(0.1))) == "10%", "scaled Float precision")
    f.numberStyle = .decimal
    check(f.number(from: "1e-400") == nil && f.number(from: "1e400") == nil, "decimal range")
    f.allowsFloats = false
    check(f.number(from: "9223372036854775808") == nil, "integer range")
    f.allowsFloats = true
    f.generatesDecimalNumbers = true
    check((f.number(from: String(wide)) as? NSDecimalNumber)?.stringValue == String(wide), "decimal integer")
}

do {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    let text = "x  3. 25!"
    check(f.number(from: "3. 25") == nil, "strict inner space")
    f.isLenient = true
    check(f.number(from: "3. 25")?.doubleValue == 3.25, "lenient inner space")
    check(f.number(from: "1 2") == nil, "leniency joined adjacent digits")
    var range = NSRange(location: 1, length: text.utf16.count - 1)
    var object: AnyObject?
    try f.getObjectValue(&object, for: text, range: &range)
    check((object as? NSNumber)?.doubleValue == 3.25 && range == NSRange(location: 1, length: 7),
          "lenient parse lost source range")
    f.zeroSymbol = "zero"
    check(f.number(from: " zero ")?.intValue == 0, "surrounding spaces on zero")
    f.numberStyle = .currencyPlural
    check(f.positiveFormat == nil && f.currencyCode == nil, "plural pattern defaults")
    f.positiveFormat = "0.000"
    f.multiplier = 3
    f.maximumFractionDigits = 0
    check(f.string(from: 2.5) == "2.50 US dollars", "plural style used decimal overrides")
    f.numberStyle = .decimal
    check(f.string(from: 2) == "6", "lost overrides after changing style")
}

// The integer pass must consume the number, including its affixes.
do {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .decimal
    check(f.number(from: "42.0").map { String(cString: $0.objCType) } == "d", "decimal point lost")
    check(f.number(from: "42").map { String(cString: $0.objCType) } == "q", "integer parse")
    f.multiplier = 1.5
    f.allowsFloats = false
    let multiple: Int64 = 9_007_199_254_740_993
    check(f.number(from: String(multiple))?.int64Value == multiple / 3 * 2, "exact fractional divisor")
    check(f.number(from: String(multiple + 1)) == nil, "nonintegral quotient")
    check(f.number(from: "0") == nil, "scaled zero requires floating fallback")
    f.multiplier = -1
    let wrapped = f.number(from: String(Int64.min))
    check(wrapped?.int64Value == Int64.min && wrapped?.stringValue == String(Int64.min),
          "signed quotient overflow without floating fallback")
    check(f.number(from: String(Int64.min + 1))?.int64Value == Int64.max, "exact integer quotient")
    f.allowsFloats = true
    f.multiplier = nil
    f.zeroSymbol = "no - value"
    f.isLenient = true
    check(f.number(from: "no- value")?.doubleValue == 0, "lenient zero symbol")
}

// An unnamed style replaces the percent pattern and its implicit multiplier.
do {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    let getter = #selector(getter: NumberFormatter.numberStyle)
    let setter = #selector(setter: NumberFormatter.numberStyle)
    check(f.responds(to: getter) && "\(getter)" == "numberStyle", "Objective-C style getter")
    check(f.responds(to: setter) && "\(setter)" == "setNumberStyle:", "Objective-C style setter")
    check(f.string(from: 0.25) == "25%", "initial percent pattern")
    f.numberStyle = NumberFormatter.Style(rawValue: 99)!
    check(f.numberStyle.rawValue == 99 && f.string(from: 0.25) == "0.25", "unnamed style after percent")
}

// Exercise the scalar accessors that KVC looks up, before the first conversion.
do {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    let setter = #selector(setter: NumberFormatter.numberStyle)
    let getter = #selector(getter: NumberFormatter.numberStyle)
    // KVC needs the scalar type in the method metadata even when calling the
    // implementation with a statically chosen signature would work.
    let argument = method_copyArgumentType(class_getInstanceMethod(NumberFormatter.self, setter)!, 2)!
    let result = method_copyReturnType(class_getInstanceMethod(NumberFormatter.self, getter)!)
    defer { free(argument); free(result) }
    check(String(cString: argument) == "Q", "setNumberStyle: takes an unsigned 64-bit integer")
    check(String(cString: result) == "Q", "numberStyle returns an unsigned 64-bit integer")
    typealias SetStyle = @convention(c) (AnyObject, Selector, UInt) -> Void
    typealias GetStyle = @convention(c) (AnyObject, Selector) -> UInt
    let setStyle = unsafeBitCast(f.method(for: setter)!, to: SetStyle.self)
    let getStyle = unsafeBitCast(f.method(for: getter)!, to: GetStyle.self)
    setStyle(f, setter, 99)
    check(getStyle(f, getter) == 99 && f.numberStyle.rawValue == 99, "Objective-C style round trip")
    check(f.string(from: 1234.5) == "1,234.5", "Objective-C style setter retained percent scaling")
}

do {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    let object: NSObject = f
    let set: (Any?, String) -> Void = object.setValue(_:forKey:)
    set(99, "numberStyle")
    check(f.numberStyle.rawValue == 99, "KVC sets the raw number style")
    check(f.string(from: 1234.5) == "1,234.5", "KVC replaces the percent style before formatting")
    set(NSNumber(value: NumberFormatter.Style.percent.rawValue), "numberStyle")
    check(f.string(from: 0.75) == "75%", "KVC also takes a boxed style after formatting")
}

// NumberFormatter.md, Oracle answers. Change style before the first conversion.
for (raw, expected) in [(UInt(7), "20:34"), (99, "1,234.5"), (4096, "1,234.5"), (UInt.max, "1,234.5")] {
    let f = NumberFormatter()
    f.locale = Locale(identifier: "en_US")
    f.numberStyle = .percent
    f.numberStyle = NumberFormatter.Style(rawValue: raw)!
    check(f.numberStyle.rawValue == raw, "raw style retained after percent: \(raw)")
    check(f.string(from: 1234.5) == expected, "format after switching from percent to raw style \(raw)")
    f.numberStyle = .decimal
    check(f.string(from: 1234.5) == "1,234.5", "grouping and scale after leaving raw style \(raw)")
}

// ICU may recognize a currency code before the end of a currency name.
do {
    let f = NumberFormatter()
    f.numberStyle = .currencyPlural
    for (identifier, rendered, prefix) in [("de_DE", "12,50 Euro", "12,50 Eur"),
                                           ("fr_FR", "12,50 euros", "12,50 eur"),
                                           ("pl_PL", "12,50 złotego polskiego", "12,50 zł")] {
        f.locale = Locale(identifier: identifier)
        let text = f.string(from: 12.5)!
        check(text == rendered, "currency output in \(identifier)")
        check(f.number(from: prefix)?.doubleValue == 12.5 && f.number(from: text) == nil,
              "currency prefix versus full name in \(identifier)")
        let input = text + "!"
        check(f.number(from: input) == nil, "trailing text after currency name in \(identifier)")
        var range = NSRange(location: 0, length: input.utf16.count)
        var object: AnyObject?
        try f.getObjectValue(&object, for: input, range: &range)
        check((object as? NSNumber)?.doubleValue == 12.5 && range == NSRange(location: 0, length: prefix.utf16.count),
              "currency name range in \(identifier)")
    }
}

let gmt = TimeZone(identifier: "GMT")!

// One component alone is the empty text, whatever the instant (U10).
for single in singles {
    let text = ISO8601DateFormatter.string(from: Date(timeIntervalSinceReferenceDate: 487526400), timeZone: gmt, formatOptions: single)
    check(text == "", "\(single.rawValue) alone gave \(text)")
}

// Every option set: the type method writes what a formatter so set up writes, a text without
// characters is no date, and the options read back as given.
do {
    var numbers = Numbers()
    let zones = ["GMT", "Asia/Tokyo", "America/Los_Angeles", "Asia/Kolkata", "Pacific/Chatham"].map { TimeZone(identifier: $0)! }
    for options in everySet {
        let zone = zones[numbers.next(zones.count)]
        let date = Date(timeIntervalSinceReferenceDate: Double(numbers.next(2_000_000_000)) - 1_000_000_000 + 0.125)
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = zone
        formatter.formatOptions = options
        check(formatter.formatOptions == options, "options \(options.rawValue) read back as \(formatter.formatOptions.rawValue)")
        let text = formatter.string(from: date)
        check(ISO8601DateFormatter.string(from: date, timeZone: zone, formatOptions: options) == text, "type method, options \(options.rawValue)")
        check(formatter.date(from: "") == nil, "empty text read under options \(options.rawValue)")
    }
}

// The internet date time reads back every instant it writes, to the second, and to the
// millisecond with fractional seconds, in zones the oracle did not record.
do {
    var numbers = Numbers()
    let zones = ["GMT", "Europe/Paris", "America/St_Johns", "Asia/Kathmandu", "Pacific/Kiritimati"].map { TimeZone(identifier: $0)! }
    for _ in 0..<400 {
        let seconds = Double(numbers.next(4_000_000_000)) - 2_000_000_000
        let milliseconds = Double(numbers.next(1000)) / 1000
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = zones[numbers.next(zones.count)]
        let whole = Date(timeIntervalSinceReferenceDate: seconds)
        check(formatter.date(from: formatter.string(from: whole)) == whole, "round trip of \(seconds) in \(formatter.timeZone.identifier)")
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let fine = Date(timeIntervalSinceReferenceDate: seconds + milliseconds)
        let back = formatter.date(from: formatter.string(from: fine))
        check(back.map { abs($0.timeIntervalSince(fine)) < 0.0005 } == true, "fraction round trip of \(seconds + milliseconds)")
    }
}

// The copy is the formatter itself; nil assigned to the zone gives GMT (U14, U21).
do {
    let formatter = ISO8601DateFormatter()
    check(formatter.copy() as AnyObject === formatter, "copy is another object")
    formatter.timeZone = TimeZone(identifier: "Asia/Tokyo")!
    formatter.timeZone = nil
    check(formatter.timeZone?.identifier == "GMT", "nil zone reads \(String(describing: formatter.timeZone))")
    check(ISO8601DateFormatter.supportsSecureCoding, "supportsSecureCoding")
    check(type(of: Formatter()) == Formatter.self, "Formatter() made another class")
}

// A bit no constant names is kept by the option set ("Ended the process" for the formatter).
do {
    let options = Options(rawValue: 1 << 3 | 1)
    check(options.rawValue == 9, "unlisted bit dropped: \(options.rawValue)")
}

// A date that is not finite is handed to ICU as the toolchain's Foundation hands it ("Not
// probed"): the call returns, and gives the same text again.
for value in [Double.nan, .infinity, -.infinity] {
    let formatter = ISO8601DateFormatter()
    let date = Date(timeIntervalSinceReferenceDate: value)
    check(formatter.string(from: date) == formatter.string(from: date), "text of \(value) changed")
}

print("checks: \(checks)")
