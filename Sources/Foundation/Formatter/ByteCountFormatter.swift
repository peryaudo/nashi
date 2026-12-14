// SPDX-License-Identifier: Apache-2.0
// The class ByteCountFormatter, its option set Units and its enumeration CountStyle, from
// https://developer.apple.com/documentation/foundation/bytecountformatter and the pages of its
// members and constants (docs/spec/Foundation/ByteCountFormatter.md). The Objective-C name is the
// one the oracle prints (`Foundation/TypeIndex/compile_ByteCountFormatter_name`); the order of
// the cases of CountStyle is that of swift-corelibs-foundation's ByteCountFormatter.swift.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension ByteCountFormatter {
    public struct Units: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            nashiUnimplemented("ByteCountFormatter.Units.init(rawValue:)")
        }

        public init() {
            nashiUnimplemented("ByteCountFormatter.Units.init()")
        }

        public static var useBytes: ByteCountFormatter.Units {
            nashiUnimplemented("ByteCountFormatter.Units.useBytes")
        }

        public static var useKB: ByteCountFormatter.Units {
            nashiUnimplemented("ByteCountFormatter.Units.useKB")
        }

        public static var useMB: ByteCountFormatter.Units {
            nashiUnimplemented("ByteCountFormatter.Units.useMB")
        }

        public static var useGB: ByteCountFormatter.Units {
            nashiUnimplemented("ByteCountFormatter.Units.useGB")
        }

        public static var useTB: ByteCountFormatter.Units {
            nashiUnimplemented("ByteCountFormatter.Units.useTB")
        }

        public static var usePB: ByteCountFormatter.Units {
            nashiUnimplemented("ByteCountFormatter.Units.usePB")
        }

        public static var useEB: ByteCountFormatter.Units {
            nashiUnimplemented("ByteCountFormatter.Units.useEB")
        }

        public static var useZB: ByteCountFormatter.Units {
            nashiUnimplemented("ByteCountFormatter.Units.useZB")
        }

        public static var useYBOrHigher: ByteCountFormatter.Units {
            nashiUnimplemented("ByteCountFormatter.Units.useYBOrHigher")
        }

        public static var useAll: ByteCountFormatter.Units {
            nashiUnimplemented("ByteCountFormatter.Units.useAll")
        }
    }

    public enum CountStyle: Int, Sendable, BitwiseCopyable {
        case file
        case memory
        case decimal
        case binary
    }
}

@objc(NSByteCountFormatter)
open class ByteCountFormatter: Formatter {
    public override init() {
        nashiUnimplemented("ByteCountFormatter.init()")
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("ByteCountFormatter.init(coder:)")
    }

    open class func string(fromByteCount byteCount: Int64, countStyle: ByteCountFormatter.CountStyle) -> String {
        nashiUnimplemented("ByteCountFormatter.string(fromByteCount:countStyle:)")
    }

    open func string(fromByteCount byteCount: Int64) -> String {
        nashiUnimplemented("ByteCountFormatter.string(fromByteCount:)")
    }

    open func string(from measurement: Measurement<UnitInformationStorage>) -> String {
        nashiUnimplemented("ByteCountFormatter.string(from:)")
    }

    open class func string(from measurement: Measurement<UnitInformationStorage>, countStyle: ByteCountFormatter.CountStyle) -> String {
        nashiUnimplemented("ByteCountFormatter.string(from:countStyle:)")
    }

    open override func string(for obj: Any?) -> String? {
        nashiUnimplemented("ByteCountFormatter.string(for:)")
    }

    open var formattingContext: Formatter.Context {
        get { nashiUnimplemented("ByteCountFormatter.formattingContext") }
        set { nashiUnimplemented("ByteCountFormatter.formattingContext") }
    }

    open var countStyle: ByteCountFormatter.CountStyle {
        get { nashiUnimplemented("ByteCountFormatter.countStyle") }
        set { nashiUnimplemented("ByteCountFormatter.countStyle") }
    }

    open var allowsNonnumericFormatting: Bool {
        get { nashiUnimplemented("ByteCountFormatter.allowsNonnumericFormatting") }
        set { nashiUnimplemented("ByteCountFormatter.allowsNonnumericFormatting") }
    }

    open var includesActualByteCount: Bool {
        get { nashiUnimplemented("ByteCountFormatter.includesActualByteCount") }
        set { nashiUnimplemented("ByteCountFormatter.includesActualByteCount") }
    }

    open var isAdaptive: Bool {
        get { nashiUnimplemented("ByteCountFormatter.isAdaptive") }
        set { nashiUnimplemented("ByteCountFormatter.isAdaptive") }
    }

    open var allowedUnits: ByteCountFormatter.Units {
        get { nashiUnimplemented("ByteCountFormatter.allowedUnits") }
        set { nashiUnimplemented("ByteCountFormatter.allowedUnits") }
    }

    open var includesCount: Bool {
        get { nashiUnimplemented("ByteCountFormatter.includesCount") }
        set { nashiUnimplemented("ByteCountFormatter.includesCount") }
    }

    open var includesUnit: Bool {
        get { nashiUnimplemented("ByteCountFormatter.includesUnit") }
        set { nashiUnimplemented("ByteCountFormatter.includesUnit") }
    }

    open var zeroPadsFractionDigits: Bool {
        get { nashiUnimplemented("ByteCountFormatter.zeroPadsFractionDigits") }
        set { nashiUnimplemented("ByteCountFormatter.zeroPadsFractionDigits") }
    }
}
