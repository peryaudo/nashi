// SPDX-License-Identifier: Apache-2.0
// The program Dates: what the probes of Foundation/ValueClasses do not observe of NSDate on the
// Nashi target (docs/spec/Foundation/ValueClasses.md): equality and hashes over many intervals,
// the choices the memo names under "Not probed", the initializers and the life of the dates of a
// subclass, the locales as objects, the bridge, and the selectors. Without an argument it prints
// one line for every check that fails and, last, the number of checks made, which the test
// states. With an argument it reaches the call the argument names and must not come back.

import Foundation

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: @autoclosure () -> String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what())")
    }
}

func same<T: Equatable>(_ got: T, _ expected: T, _ what: @autoclosure () -> String, line: Int = #line) {
    check(got == expected, "\(what()): got \(got), not \(expected)", line: line)
}

func date(_ interval: Double) -> NSDate {
    NSDate(timeIntervalSinceReferenceDate: interval)
}

nonisolated(unsafe) var living = 0

/// Made as the page asks of a subclass; counts its instances.
final class Moment: NSDate, @unchecked Sendable {
    private let stored: TimeInterval

    override init() {
        stored = 0
        super.init()
        living += 1
    }

    override init(timeIntervalSinceReferenceDate ti: TimeInterval) {
        stored = ti
        super.init()
        living += 1
    }

    required init?(coder: NSCoder) {
        fatalError("not made from a coder")
    }

    override var timeIntervalSinceReferenceDate: TimeInterval { stored }

    deinit { living -= 1 }
}

/// Hands its interval to NSDate, which makes no date of a subclass.
final class Forwarding: NSDate, @unchecked Sendable {}

if CommandLine.arguments.count > 1 {
    switch CommandLine.arguments[1] {
    case "subclass-forwards": _ = Forwarding(timeIntervalSinceReferenceDate: 10)
    case "subclass-forwards-1970": _ = Forwarding(timeIntervalSince1970: 10)
    case "init-coder": _ = NSDate(coder: NSCoder())
    case "encode-with": date(0).encode(with: NSCoder())
    case "description-dictionary": _ = date(0).description(with: ["NSDateFormatString": "%Y"])
    default: print("no such case")
    }
    print("came back")
    exit(0)
}

// Comparing and equality of every pair agree, and dates that are equal hash alike.
do {
    let intervals: [Double] = [0, -0.0, 1, 1.25, 1.75, -1.25, 86400, 700_000_000.5, 1e15, 1e300, -1e300, .infinity, -.infinity, .nan, .leastNonzeroMagnitude]
    for (row, a) in intervals.enumerated() {
        for (column, b) in intervals.enumerated() {
            let equal = a == b || (a.isNaN && b.isNaN)
            let one = date(a), other = date(b)
            same(one.isEqual(other), equal, "isEqual of \(a) and \(b)")
            same(one.isEqual(to: other as Date), equal, "isEqual(to:) of \(a) and \(b)")
            check(!equal || one.hash == other.hash, "the hashes of \(a) and \(b), which are equal")
            same(one.compare(other as Date), a < b ? .orderedAscending : a > b ? .orderedDescending : .orderedSame, "compare of \(a) and \(b) (\(row), \(column))")
        }
        check((date(a) as Date).timeIntervalSinceReferenceDate.bitPattern == a.bitPattern, "\(a) crosses the bridge unchanged")
    }
    let one = date(3)
    check(one.copy() as AnyObject === one, "a copy is the date itself")
}

// A subclass: every initializer that is not its own ends in its own, and its dates go once.
do {
    let moment = Moment(timeIntervalSince1970: NSTimeIntervalSince1970 + 5)
    same(moment.timeIntervalSinceReferenceDate, 5, "init(timeIntervalSince1970:)")
    same(Moment(timeInterval: 2, since: moment as Date).timeIntervalSinceReferenceDate, 7, "init(timeInterval:since:)")
    check(abs(Moment(timeIntervalSinceNow: 1000).timeIntervalSinceNow - 1000) < 10, "init(timeIntervalSinceNow:)")
    let later: Moment = moment.addingTimeInterval(3)
    same(later.timeIntervalSinceReferenceDate, 8, "addingTimeInterval(_:)")
    same(living, 2, "two dates live")
    for step in 0..<100 {
        _ = later.addingTimeInterval(Double(step))
    }
    same(living, 2, "those made and dropped are gone")
    check(type(of: date(1).addingTimeInterval(1)) == NSDate.self, "a date of NSDate gives one of NSDate")
    same(later.laterDate(moment as Date), later as Date, "laterDate(_:)")
    same(later.description(with: nil), "2001-01-01 00:00:08 +0000", "description(with:)")
}
same(living, 0, "every date of the subclass is gone")

// The locale as a value and as an object.
do {
    let kept = NSTimeZone.default
    NSTimeZone.default = TimeZone(identifier: "Asia/Tokyo")!
    for identifier in ["en_US", "fr_FR", "ja_JP"] {
        let text = date(0).description(with: Locale(identifier: identifier))
        same(text, Date(timeIntervalSinceReferenceDate: 0).description(with: Locale(identifier: identifier)), "\(identifier) as the value's")
        same(date(0).description(with: NSLocale(localeIdentifier: identifier)), text, "\(identifier) as an NSLocale")
        check(text != date(0).description, "\(identifier) is not the plain text")
    }
    NSTimeZone.default = kept
}

// The bridge in both directions and as a key.
do {
    let any: Any = date(6)
    same(any as? Date, Date(timeIntervalSinceReferenceDate: 6), "an NSDate as a Date")
    let keys: [AnyHashable: Int] = [date(6): 1]
    same(keys[Date(timeIntervalSinceReferenceDate: 6)], 1, "an NSDate and its Date are one key")
}

// The selectors of the Objective-C names.
for selector in ["initWithTimeIntervalSinceReferenceDate:", "initWithTimeIntervalSince1970:", "initWithTimeIntervalSinceNow:", "initWithTimeInterval:sinceDate:", "initWithCoder:",
                 "encodeWithCoder:", "timeIntervalSinceReferenceDate", "timeIntervalSince1970", "timeIntervalSinceNow", "timeIntervalSinceDate:", "dateByAddingTimeInterval:",
                 "isEqualToDate:", "earlierDate:", "laterDate:", "copyWithZone:", "description", "descriptionWithLocale:"] {
    check(class_respondsToSelector(NSDate.self, Selector(selector)), "-[NSDate \(selector)]")
}
for selector in ["timeIntervalSinceReferenceDate", "distantFuture", "distantPast", "now", "supportsSecureCoding"] {
    check(class_respondsToSelector(object_getClass(NSDate.self), Selector(selector)), "+[NSDate \(selector)]")
}

print("checks: \(checks)")
