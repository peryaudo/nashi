// SPDX-License-Identifier: Apache-2.0
// API and oracle observations are recorded in docs/spec/Foundation/ByteCountFormatter.md.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension ByteCountFormatter {
    @frozen
    public struct Units: OptionSet, Sendable, BitwiseCopyable {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }

        public init() {
            self.init(rawValue: 0)
        }

        public static let useBytes = Units(rawValue: 1 << 0)
        public static let useKB = Units(rawValue: 1 << 1)
        public static let useMB = Units(rawValue: 1 << 2)
        public static let useGB = Units(rawValue: 1 << 3)
        public static let useTB = Units(rawValue: 1 << 4)
        public static let usePB = Units(rawValue: 1 << 5)
        public static let useEB = Units(rawValue: 1 << 6)
        public static let useZB = Units(rawValue: 1 << 7)
        public static let useYBOrHigher = Units(rawValue: 0xFF << 8)
        public static let useAll = Units(rawValue: 0xFFFF)
    }

    @frozen
    public struct CountStyle: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public let rawValue: Int

        public init?(rawValue: Int) {
            self.rawValue = rawValue
        }

        public static let file = CountStyle(rawValue: 0)!
        public static let memory = CountStyle(rawValue: 1)!
        public static let decimal = CountStyle(rawValue: 2)!
        public static let binary = CountStyle(rawValue: 3)!
    }
}

@objc(NSByteCountFormatter)
open class ByteCountFormatter: Formatter {
    public override init() {
        super.init()
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        precondition(coder.allowsKeyedCoding, "ByteCountFormatter requires a keyed coder")
        super.init()
        if let archive = coder as? NSKeyedUnarchiver, archive.containsValue(forKey: "formattingContext") {
            // The earlier Nashi encoder always wrote all nine settings.
            formattingContext = Formatter.Context(rawValue: archive.decodeInteger(forKey: "formattingContext")) ?? .unknown
            countStyle = CountStyle(rawValue: archive.decodeInteger(forKey: "countStyle"))!
            allowedUnits = Units(rawValue: UInt(truncatingIfNeeded: archive.decodeInt64(forKey: "allowedUnits")))
            allowsNonnumericFormatting = !archive.decodeBool(forKey: "numericOnly")
            includesActualByteCount = archive.decodeBool(forKey: "includesActualByteCount")
            isAdaptive = !archive.decodeBool(forKey: "nonadaptive")
            includesCount = !archive.decodeBool(forKey: "excludesCount")
            includesUnit = !archive.decodeBool(forKey: "excludesUnit")
            zeroPadsFractionDigits = archive.decodeBool(forKey: "zeroPadsFractionDigits")
            return
        }
        includesActualByteCount = coder.decodeBool(forKey: "NSActual")
        isAdaptive = !coder.decodeBool(forKey: "NSNoAdaptive")
        includesCount = !coder.decodeBool(forKey: "NSNoCount")
        allowsNonnumericFormatting = !coder.decodeBool(forKey: "NSNoNonnumeric")
        includesUnit = !coder.decodeBool(forKey: "NSNoUnit")
        zeroPadsFractionDigits = coder.decodeBool(forKey: "NSZeroPad")
        formattingContext = Formatter.Context(rawValue: Int(coder.decodeInt32(forKey: "NSFormattingContext"))) ?? .unknown
        countStyle = CountStyle(rawValue: Int(coder.decodeInt32(forKey: "NSKBSize")))!
        allowedUnits = Units(rawValue: UInt(UInt32(bitPattern: coder.decodeInt32(forKey: "NSUnits"))))
    }

    @objc(encodeWithCoder:)
    open override func encode(with coder: NSCoder) {
        precondition(coder.allowsKeyedCoding, "ByteCountFormatter requires a keyed coder")
        if includesActualByteCount { coder.encode(true, forKey: "NSActual") }
        if !isAdaptive { coder.encode(true, forKey: "NSNoAdaptive") }
        if !includesCount { coder.encode(true, forKey: "NSNoCount") }
        if !allowsNonnumericFormatting { coder.encode(true, forKey: "NSNoNonnumeric") }
        if !includesUnit { coder.encode(true, forKey: "NSNoUnit") }
        if zeroPadsFractionDigits { coder.encode(true, forKey: "NSZeroPad") }
        if formattingContext != .unknown {
            coder.encode(Int32(formattingContext.rawValue), forKey: "NSFormattingContext")
        }
        if countStyle != .file {
            coder.encode(Int32(truncatingIfNeeded: countStyle.rawValue), forKey: "NSKBSize")
        }
        if !allowedUnits.isEmpty {
            coder.encode(Int32(truncatingIfNeeded: allowedUnits.rawValue), forKey: "NSUnits")
        }
    }

    open class func string(fromByteCount byteCount: Int64, countStyle: CountStyle) -> String {
        let formatter = ByteCountFormatter()
        formatter.storedStyle = countStyle
        return formatter.string(fromByteCount: byteCount)
    }

    open func string(fromByteCount byteCount: Int64) -> String {
        format(NSNumber(value: byteCount))
    }

    open func string(from measurement: Measurement<UnitInformationStorage>) -> String {
        let bytes = measurement.converted(to: .bytes).value.rounded(.towardZero)
        if let exact = Int64(exactly: bytes) {
            return string(fromByteCount: exact)
        }
        return format(NSNumber(value: bytes))
    }

    open class func string(from measurement: Measurement<UnitInformationStorage>, countStyle: CountStyle) -> String {
        let formatter = ByteCountFormatter()
        formatter.storedStyle = countStyle
        return formatter.string(from: measurement)
    }

    open override func string(for obj: Any?) -> String? {
        if let measurement = obj as? NSMeasurement {
            guard let unit = measurement.unit as? UnitInformationStorage else {
                preconditionFailure("ByteCountFormatter requires an information-storage measurement")
            }
            return string(from: Measurement(value: measurement.doubleValue, unit: unit))
        }
        if let number = obj as? NSNumber {
            return string(fromByteCount: number.int64Value)
        }
        return nil
    }

    open var formattingContext: Formatter.Context = .unknown
    open var countStyle: CountStyle {
        get { storedStyle }
        set { storedStyle = CountStyle(rawValue: Int(Int32(truncatingIfNeeded: newValue.rawValue)))! }
    }
    open var allowsNonnumericFormatting = true
    open var includesActualByteCount = false
    open var isAdaptive = true
    open var allowedUnits: Units {
        get { storedUnits }
        set { storedUnits = Units(rawValue: UInt(UInt32(truncatingIfNeeded: newValue.rawValue))) }
    }
    open var includesCount = true
    open var includesUnit = true
    open var zeroPadsFractionDigits = false

    private var storedStyle: CountStyle = .file
    private var storedUnits: Units = []

    @objc(copyWithZone:)
    open override func copy(with zone: NSZone? = nil) -> Any {
        let copy = ByteCountFormatter()
        copy.formattingContext = formattingContext
        copy.countStyle = countStyle
        copy.allowsNonnumericFormatting = allowsNonnumericFormatting
        copy.includesActualByteCount = includesActualByteCount
        copy.isAdaptive = isAdaptive
        copy.allowedUnits = allowedUnits
        copy.includesCount = includesCount
        copy.includesUnit = includesUnit
        copy.zeroPadsFractionDigits = zeroPadsFractionDigits
        return copy
    }

    private static let unitLabels = ["bytes", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"]

    private func fractionDigits(for magnitude: Double, unit: Int) -> Int {
        guard unit > 0 else { return 0 }
        if isAdaptive { return min(unit - 1, 2) }
        if magnitude == 0 { return 0 }
        if magnitude >= 100 { return 0 }
        if magnitude >= 10 { return 1 }
        var digits = 2
        var powerOfTen = 1.0
        while magnitude < 1 / powerOfTen {
            digits += 1
            powerOfTen *= 10
        }
        return digits
    }

    private func format(_ count: NSNumber) -> String {
        let value = count.doubleValue
        let magnitude = abs(value)
        let useBinary = countStyle == .binary || countStyle == .memory
        let base: Double = useBinary ? 1024 : 1000
        let selected = allowedUnits.intersection(.useAll)
        let units = selected.isEmpty ? Units.useAll : selected
        let indices = Self.unitLabels.indices.filter { index in
            let mask = index == 8 ? Units.useYBOrHigher.rawValue : 1 << index
            return units.rawValue & mask != 0
        }
        var unit = indices.first ?? 0
        var divisor = 1.0
        if value.isFinite {
            // A unit can carry when rounding in the preceding unit reaches the radix.
            // This threshold applies even when the preceding unit is masked out.
            var power = 1.0
            var chosenPower = 1.0
            for index in Self.unitLabels.indices.dropFirst() {
                power *= base
                if index == unit { chosenPower = power }
                let digits = fractionDigits(for: base, unit: index - 1)
                let halfStep = index == 1 ? 0 : 0.5 / [1.0, 10.0, 100.0][digits]
                if indices.contains(index), magnitude >= (base - halfStep) * (power / base) {
                    unit = index
                    chosenPower = power
                }
            }
            divisor = chosenPower
        } else {
            unit = 0
        }

        let showCount = includesCount || !includesUnit
        let showUnit = includesUnit || !includesCount
        if value == 0, allowsNonnumericFormatting, showCount, showUnit {
            return selected.contains(.useBytes) && !selected.contains(.useKB)
                ? "Zero bytes" : "Zero KB"
        }
        let label = unit == 0 && magnitude == 1 ? "byte" : Self.unitLabels[unit]
        guard showCount else { return label }

        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.roundingMode = .halfUp
        formatter.positiveInfinitySymbol = "+∞"
        formatter.negativeInfinitySymbol = "-∞"
        let scaled = value / divisor
        let digits = fractionDigits(for: abs(scaled), unit: unit)
        formatter.maximumFractionDigits = digits
        formatter.minimumFractionDigits = zeroPadsFractionDigits ? digits : 0
        let number: NSNumber
        if unit == 0 {
            number = count
        } else if useBinary, digits == 0, case .integer(let bytes) = count.contents,
                  let step = UInt64(exactly: divisor) {
            // Use the integer quotient beyond Double's guaranteed 15 decimal digits.
            if abs(scaled) >= 1e15 {
                let quotient = UInt64(bitPattern: bytes) / step
                number = bytes < 0 ? NSNumber(value: Double(quotient)) : NSNumber(value: quotient)
            } else {
                number = NSNumber(value: scaled.rounded(.toNearestOrAwayFromZero))
            }
        } else {
            number = NSNumber(value: scaled)
        }
        let text = formatter.string(from: number)!
        guard showUnit else { return text }
        if includesActualByteCount, unit != 0 {
            formatter.minimumFractionDigits = 0
            formatter.maximumFractionDigits = 0
            return "\(text) \(label) (\(formatter.string(from: count)!) bytes)"
        }
        return "\(text) \(label)"
    }
}
