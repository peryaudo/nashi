// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nscalendar/unit: the option set that
// `NSDateComponents.value(forComponent:)` and `setValue(_:forComponent:)` take, with its current
// members (docs/spec/Foundation/DateComponents.md, "Declarations"). Every body is a trap.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension NSCalendar {
    public struct Unit: OptionSet, Sendable {
        public var rawValue: UInt {
            nashiUnimplemented("NSCalendar.Unit.rawValue")
        }

        public init(rawValue: UInt) {
            nashiUnimplemented("NSCalendar.Unit.init(rawValue:)")
        }

        public static var era: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.era")
        }

        public static var year: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.year")
        }

        public static var yearForWeekOfYear: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.yearForWeekOfYear")
        }

        public static var quarter: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.quarter")
        }

        public static var month: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.month")
        }

        @available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
        public static var isLeapMonth: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.isLeapMonth")
        }

        public static var weekOfYear: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.weekOfYear")
        }

        public static var weekOfMonth: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.weekOfMonth")
        }

        public static var weekday: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.weekday")
        }

        public static var weekdayOrdinal: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.weekdayOrdinal")
        }

        public static var day: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.day")
        }

        @available(iOS 18.0, macOS 15.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
        public static var dayOfYear: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.dayOfYear")
        }

        @available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, visionOS 26.0, *)
        public static var isRepeatedDay: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.isRepeatedDay")
        }

        public static var hour: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.hour")
        }

        public static var minute: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.minute")
        }

        public static var second: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.second")
        }

        public static var nanosecond: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.nanosecond")
        }

        public static var calendar: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.calendar")
        }

        public static var timeZone: NSCalendar.Unit {
            nashiUnimplemented("NSCalendar.Unit.timeZone")
        }
    }
}
