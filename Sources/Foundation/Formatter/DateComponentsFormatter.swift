// SPDX-License-Identifier: Apache-2.0
// The class DateComponentsFormatter with its nested types UnitsStyle and ZeroFormattingBehavior,
// from https://developer.apple.com/documentation/foundation/datecomponentsformatter and the pages
// of its members and constants (docs/spec/Foundation/DateComponentsFormatter.md). The Objective-C
// name is the one the golden of Foundation/TypeIndex/compile_DateComponentsFormatter_name records.
// The raw values of both nested types are undocumented (memo, U1 and U2), so neither type states
// them yet.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSDateComponentsFormatter)
open class DateComponentsFormatter: Formatter, @unchecked Sendable {
    public enum UnitsStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        case positional
        case abbreviated
        case short
        case full
        case spellOut
        case brief

        public init?(rawValue: Int) {
            nashiUnimplemented("DateComponentsFormatter.UnitsStyle.init(rawValue:)")
        }

        public var rawValue: Int {
            nashiUnimplemented("DateComponentsFormatter.UnitsStyle.rawValue")
        }
    }

    public struct ZeroFormattingBehavior: OptionSet, Sendable, BitwiseCopyable {
        public init(rawValue: UInt) {
            nashiUnimplemented("DateComponentsFormatter.ZeroFormattingBehavior.init(rawValue:)")
        }

        public init() {
            nashiUnimplemented("DateComponentsFormatter.ZeroFormattingBehavior.init()")
        }

        public var rawValue: UInt {
            nashiUnimplemented("DateComponentsFormatter.ZeroFormattingBehavior.rawValue")
        }

        public static var `default`: DateComponentsFormatter.ZeroFormattingBehavior {
            nashiUnimplemented("DateComponentsFormatter.ZeroFormattingBehavior.default")
        }

        public static var dropLeading: DateComponentsFormatter.ZeroFormattingBehavior {
            nashiUnimplemented("DateComponentsFormatter.ZeroFormattingBehavior.dropLeading")
        }

        public static var dropMiddle: DateComponentsFormatter.ZeroFormattingBehavior {
            nashiUnimplemented("DateComponentsFormatter.ZeroFormattingBehavior.dropMiddle")
        }

        public static var dropTrailing: DateComponentsFormatter.ZeroFormattingBehavior {
            nashiUnimplemented("DateComponentsFormatter.ZeroFormattingBehavior.dropTrailing")
        }

        public static var dropAll: DateComponentsFormatter.ZeroFormattingBehavior {
            nashiUnimplemented("DateComponentsFormatter.ZeroFormattingBehavior.dropAll")
        }

        public static var pad: DateComponentsFormatter.ZeroFormattingBehavior {
            nashiUnimplemented("DateComponentsFormatter.ZeroFormattingBehavior.pad")
        }
    }

    open func string(from components: DateComponents) -> String? {
        nashiUnimplemented("DateComponentsFormatter.string(from:)")
    }

    open override func string(for obj: Any?) -> String? {
        nashiUnimplemented("DateComponentsFormatter.string(for:)")
    }

    open func string(from startDate: Date, to endDate: Date) -> String? {
        nashiUnimplemented("DateComponentsFormatter.string(from:to:)")
    }

    open func string(from ti: TimeInterval) -> String? {
        nashiUnimplemented("DateComponentsFormatter.string(from:)")
    }

    open class func localizedString(from components: DateComponents, unitsStyle: DateComponentsFormatter.UnitsStyle) -> String? {
        nashiUnimplemented("DateComponentsFormatter.localizedString(from:unitsStyle:)")
    }

    open var allowedUnits: NSCalendar.Unit {
        get { nashiUnimplemented("DateComponentsFormatter.allowedUnits") }
        set { nashiUnimplemented("DateComponentsFormatter.allowedUnits") }
    }

    open var allowsFractionalUnits: Bool {
        get { nashiUnimplemented("DateComponentsFormatter.allowsFractionalUnits") }
        set { nashiUnimplemented("DateComponentsFormatter.allowsFractionalUnits") }
    }

    open var calendar: Calendar? {
        get { nashiUnimplemented("DateComponentsFormatter.calendar") }
        set { nashiUnimplemented("DateComponentsFormatter.calendar") }
    }

    open var collapsesLargestUnit: Bool {
        get { nashiUnimplemented("DateComponentsFormatter.collapsesLargestUnit") }
        set { nashiUnimplemented("DateComponentsFormatter.collapsesLargestUnit") }
    }

    open var includesApproximationPhrase: Bool {
        get { nashiUnimplemented("DateComponentsFormatter.includesApproximationPhrase") }
        set { nashiUnimplemented("DateComponentsFormatter.includesApproximationPhrase") }
    }

    open var includesTimeRemainingPhrase: Bool {
        get { nashiUnimplemented("DateComponentsFormatter.includesTimeRemainingPhrase") }
        set { nashiUnimplemented("DateComponentsFormatter.includesTimeRemainingPhrase") }
    }

    open var maximumUnitCount: Int {
        get { nashiUnimplemented("DateComponentsFormatter.maximumUnitCount") }
        set { nashiUnimplemented("DateComponentsFormatter.maximumUnitCount") }
    }

    open var unitsStyle: DateComponentsFormatter.UnitsStyle {
        get { nashiUnimplemented("DateComponentsFormatter.unitsStyle") }
        set { nashiUnimplemented("DateComponentsFormatter.unitsStyle") }
    }

    open var zeroFormattingBehavior: DateComponentsFormatter.ZeroFormattingBehavior {
        get { nashiUnimplemented("DateComponentsFormatter.zeroFormattingBehavior") }
        set { nashiUnimplemented("DateComponentsFormatter.zeroFormattingBehavior") }
    }

    open var formattingContext: Formatter.Context {
        get { nashiUnimplemented("DateComponentsFormatter.formattingContext") }
        set { nashiUnimplemented("DateComponentsFormatter.formattingContext") }
    }

    open var referenceDate: Date? {
        get { nashiUnimplemented("DateComponentsFormatter.referenceDate") }
        set { nashiUnimplemented("DateComponentsFormatter.referenceDate") }
    }

    open func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String,
                             errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool {
        nashiUnimplemented("DateComponentsFormatter.getObjectValue(_:for:errorDescription:)")
    }
}
