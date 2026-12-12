// SPDX-License-Identifier: Apache-2.0
// The program Formatters: coding entry points on the Nashi target and what the probes of
// Foundation/ISO8601DateFormatter do not observe (docs/spec/Foundation/ISO8601DateFormatter.md,
// "Not probed" and "Ended the process"): every option set the formatter takes, instants and
// zones the oracle did not record, and the choices recorded as unobserved. Without an argument
// it prints one line for every check that fails and, last, the number of checks made, which the
// test states. With an argument it reaches the call the argument names and must not come back.

import Foundation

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
    case "number-init-coder": _ = NumberFormatter(coder: NSCoder())
    case "number-encode-with": NumberFormatter().encode(with: NSCoder())
    case "number-archive": _ = try? NSKeyedArchiver.archivedData(withRootObject: NumberFormatter(), requiringSecureCoding: false)
    case "unarchiver-init": _ = try? NSKeyedUnarchiver(forReadingFrom: Data())
    case "formatter-copy": _ = Formatter().copy()
    default: break
    }
    print("returned")
    exit(1)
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
