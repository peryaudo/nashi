// SPDX-License-Identifier: Apache-2.0
// The class ISO8601DateFormatter and its option set Options, from
// https://developer.apple.com/documentation/foundation/iso8601dateformatter, the pages of its
// members and constants, and the oracle's answers (docs/spec/Foundation/ISO8601DateFormatter.md).
// A member whose signature names Date, TimeZone or Options has no selector yet, since those
// value types convert to no Objective-C object on the target. `init(coder:)`,
// `encode(with:)` and `supportsSecureCoding` come from NSCoding and NSSecureCoding
// (https://developer.apple.com/documentation/foundation/nssecurecoding).

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSISO8601DateFormatter)
open class ISO8601DateFormatter: Formatter, NSSecureCoding {
    public struct Options: OptionSet, Sendable {
        public var rawValue: UInt {
            nashiUnimplemented("ISO8601DateFormatter.Options.rawValue")
        }

        public init(rawValue: UInt) {
            nashiUnimplemented("ISO8601DateFormatter.Options.init(rawValue:)")
        }

        public init() {
            nashiUnimplemented("ISO8601DateFormatter.Options.init()")
        }

        public static var withYear: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withYear")
        }

        public static var withMonth: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withMonth")
        }

        public static var withWeekOfYear: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withWeekOfYear")
        }

        public static var withDay: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withDay")
        }

        public static var withTime: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withTime")
        }

        public static var withTimeZone: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withTimeZone")
        }

        public static var withSpaceBetweenDateAndTime: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withSpaceBetweenDateAndTime")
        }

        public static var withDashSeparatorInDate: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withDashSeparatorInDate")
        }

        public static var withColonSeparatorInTime: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withColonSeparatorInTime")
        }

        public static var withColonSeparatorInTimeZone: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withColonSeparatorInTimeZone")
        }

        public static var withFullDate: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withFullDate")
        }

        public static var withFullTime: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withFullTime")
        }

        public static var withInternetDateTime: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withInternetDateTime")
        }

        public static var withFractionalSeconds: ISO8601DateFormatter.Options {
            nashiUnimplemented("ISO8601DateFormatter.Options.withFractionalSeconds")
        }
    }

    public override init() {
        nashiUnimplemented("ISO8601DateFormatter.init()")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("ISO8601DateFormatter.init(coder:)")
    }

    @objc(encodeWithCoder:)
    open override func encode(with coder: NSCoder) {
        nashiUnimplemented("ISO8601DateFormatter.encode(with:)")
    }

    @objc
    public class var supportsSecureCoding: Bool {
        nashiUnimplemented("ISO8601DateFormatter.supportsSecureCoding")
    }

    open override func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("ISO8601DateFormatter.copy(with:)")
    }

    open var formatOptions: ISO8601DateFormatter.Options {
        get { nashiUnimplemented("ISO8601DateFormatter.formatOptions") }
        set { nashiUnimplemented("ISO8601DateFormatter.formatOptions") }
    }

    open var timeZone: TimeZone! {
        get { nashiUnimplemented("ISO8601DateFormatter.timeZone") }
        set { nashiUnimplemented("ISO8601DateFormatter.timeZone") }
    }

    open func string(from date: Date) -> String {
        nashiUnimplemented("ISO8601DateFormatter.string(from:)")
    }

    open func date(from string: String) -> Date? {
        nashiUnimplemented("ISO8601DateFormatter.date(from:)")
    }

    open class func string(from date: Date, timeZone: TimeZone, formatOptions: ISO8601DateFormatter.Options = []) -> String {
        nashiUnimplemented("ISO8601DateFormatter.string(from:timeZone:formatOptions:)")
    }
}
