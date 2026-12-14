// SPDX-License-Identifier: Apache-2.0
// The class ISO8601DateFormatter and its option set Options, from
// https://developer.apple.com/documentation/foundation/iso8601dateformatter, the pages of its
// members and constants, and the oracle's answers (docs/spec/Foundation/ISO8601DateFormatter.md).
// A member whose signature names Date, TimeZone or Options has no selector yet, since those
// value types convert to no Objective-C object on the target. `init(coder:)`,
// `encode(with:)` and `supportsSecureCoding` come from NSCoding and NSSecureCoding
// (https://developer.apple.com/documentation/foundation/nssecurecoding).
//
// The text is that of an ICU date format with the pattern the options stand for
// (ISO8601Pattern.swift and ICUDateFormat.swift of ThirdParty/swift-corelibs-foundation), made again
// when an option or the zone changes.

import ObjectiveC
import FoundationEssentials

@objc(NSISO8601DateFormatter)
open class ISO8601DateFormatter: Formatter, NSSecureCoding {
    @frozen
    public struct Options: BitwiseCopyable, Equatable, ExpressibleByArrayLiteral,
        OptionSet, RawRepresentable, Sendable, SetAlgebra
    {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }

        public init() {
            rawValue = 0
        }

        // U17: the raw values the oracle records (`Options_raw_values_of_single_options`,
        // `Options_raw_values_of_combined_options`).
        public static var withYear: ISO8601DateFormatter.Options { Options(rawValue: 1 << 0) }

        public static var withMonth: ISO8601DateFormatter.Options { Options(rawValue: 1 << 1) }

        public static var withWeekOfYear: ISO8601DateFormatter.Options { Options(rawValue: 1 << 2) }

        public static var withDay: ISO8601DateFormatter.Options { Options(rawValue: 1 << 4) }

        public static var withTime: ISO8601DateFormatter.Options { Options(rawValue: 1 << 5) }

        public static var withTimeZone: ISO8601DateFormatter.Options { Options(rawValue: 1 << 6) }

        public static var withSpaceBetweenDateAndTime: ISO8601DateFormatter.Options { Options(rawValue: 1 << 7) }

        public static var withDashSeparatorInDate: ISO8601DateFormatter.Options { Options(rawValue: 1 << 8) }

        public static var withColonSeparatorInTime: ISO8601DateFormatter.Options { Options(rawValue: 1 << 9) }

        public static var withColonSeparatorInTimeZone: ISO8601DateFormatter.Options { Options(rawValue: 1 << 10) }

        public static var withFullDate: ISO8601DateFormatter.Options {
            [.withYear, .withMonth, .withDay, .withDashSeparatorInDate]
        }

        public static var withFullTime: ISO8601DateFormatter.Options {
            [.withTime, .withTimeZone, .withColonSeparatorInTime, .withColonSeparatorInTimeZone]
        }

        public static var withInternetDateTime: ISO8601DateFormatter.Options { [.withFullDate, .withFullTime] }

        public static var withFractionalSeconds: ISO8601DateFormatter.Options { Options(rawValue: 1 << 11) }

        /// Every option a constant names; a formatter takes no other bit ("Ended the process").
        static var named: ISO8601DateFormatter.Options {
            [.withInternetDateTime, .withWeekOfYear, .withSpaceBetweenDateAndTime, .withFractionalSeconds]
        }
    }

    private var options: Options = .withInternetDateTime
    private var zone = ISO8601DateFormatter.gmt
    private var cached: ICUDateFormat?

    private static var gmt: TimeZone { TimeZone(identifier: "GMT")! }

    public override init() {
        super.init()
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding else {
            coder.failWithError(codingError())
            return nil
        }

        if coder.containsValue(forKey: "NS.timeZone") {
            guard let decodedZone = coder.decodeObject(of: NSTimeZone.self, forKey: "NS.timeZone")
            else { return nil }
            zone = decodedZone.value
        }
        if coder.containsValue(forKey: "NS.formatOptions") {
            let decodedOptions = Options(rawValue: UInt(truncatingIfNeeded: coder.decodeInt64(forKey: "NS.formatOptions")))
            guard Options.named.isSuperset(of: decodedOptions) else {
                if coder.error == nil { coder.failWithError(codingError()) }
                return nil
            }
            options = decodedOptions
        }
        guard coder.error == nil else { return nil }
        super.init()
    }

    @objc(encodeWithCoder:)
    open override func encode(with coder: NSCoder) {
        guard coder.allowsKeyedCoding else { return coder.failWithError(codingError()) }
        coder.encode(NSTimeZone.archiveObject(for: zone), forKey: "NS.timeZone")
        coder.encode(Int64(bitPattern: UInt64(options.rawValue)), forKey: "NS.formatOptions")
    }

    /// True, as the oracle answered (docs/spec/Foundation/ISO8601DateFormatter.md).
    @objc
    public class var supportsSecureCoding: Bool {
        true
    }

    /// U21: the copy is the formatter itself (`copy_is_distinct_object`, `copy_is_independent`).
    open override func copy(with zone: NSZone? = nil) -> Any {
        self
    }

    open var formatOptions: ISO8601DateFormatter.Options {
        get { options }
        set {
            if !Options.named.isSuperset(of: newValue) {
                fatalError("ISO8601DateFormatter.formatOptions: the value must be empty or made of the named options only")
            }
            options = newValue
            cached = nil
        }
    }

    /// U14: assigning nil gives GMT again (`timeZone_set_nil`).
    open var timeZone: TimeZone! {
        get { zone }
        set {
            zone = newValue ?? ISO8601DateFormatter.gmt
            cached = nil
        }
    }

    open func string(from date: Date) -> String {
        icuFormat().string(from: date)
    }

    /// Text without a character holds no date under any options (`formatOptions_empty_date_from`,
    /// `date_from_empty_string_*_option`).
    open func date(from string: String) -> Date? {
        string.isEmpty ? nil : icuFormat().date(from: string)
    }

    open class func string(from date: Date, timeZone: TimeZone, formatOptions: ISO8601DateFormatter.Options = []) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = timeZone
        formatter.formatOptions = formatOptions
        return formatter.string(from: date)
    }

    private func icuFormat() -> ICUDateFormat {
        if let cached { return cached }
        guard let made = ICUDateFormat(pattern: ISO8601Pattern.pattern(for: options), timeZone: zone) else {
            preconditionFailure("ICU could not open a date format for the time zone \(zone.identifier)")
        }
        cached = made
        return made
    }
}
