// SPDX-License-Identifier: Apache-2.0
// The number class, from https://developer.apple.com/documentation/foundation/nsnumber and the
// pages of its members, and the initializers that Int, Double and Bool take from a number, with
// the answers of the oracle (docs/spec/Foundation/NSNumber.md). What the pages leave open and
// the oracle did not answer follows CoreFoundation's number as Apple publishes it
// (swiftlang/swift-corelibs-foundation, Sources/CoreFoundation/CFNumber.c and
// include/ForFoundationOnly.h): the type a number is stored as, the conversion of a
// floating-point value to an integer of 128 bits, and the hash. The selectors are those of
// the Objective-C side of the pages; `decimalValue` and `compare(_:)` carry none, since Decimal
// and ComparisonResult are Swift types that Objective-C cannot express here. The pages spell the
// type of the `signed char` members CChar, which is Int8 on iOS; they are declared with Int8, so
// that the overload does not depend on what CChar names on the host.
//
// A number is the value its superclass holds: the bytes of one of seven C types and that
// type's encoding. `c`, `s`, `i` and `q` are the signed integers of 1, 2, 4 and 8 bytes, `Q`
// an unsigned integer above the largest signed one, `f` and `d` the floating-point types.

import ObjectiveC
import FoundationEssentials
import FoundationInternationalization
internal import NashiRuntime

/// What a number holds, read from its bytes.
internal enum NumberContents {
    case integer(Int64)
    /// Always above `Int64.max`.
    case unsigned(UInt64)
    case float(Float)
    case double(Double)
}

/// Lets a convenience initializer of the class answer with an object that already exists.
internal protocol SharedInstanceInitializable {}

extension SharedInstanceInitializable {
    internal init(shared instance: Self) {
        self = instance
    }
}

@objc(NSNumber)
open class NSNumber: NSValue, SharedInstanceInitializable, @unchecked Sendable {
    /// The two Boolean numbers; every number made from a `Bool` is one of them.
    internal static let yes = NSNumber(boolean: true)
    internal static let no = NSNumber(boolean: false)

    private init(boolean value: Bool) {
        var held: Int8 = value ? 1 : 0
        super.init(scalar: &held, size: 1, encoding: "c")
    }

    @objc(initWithBool:)
    public convenience init(value: Bool) {
        if Self.self == NSNumber.self {
            self.init(shared: unsafeDowncast(value ? NSNumber.yes : NSNumber.no, to: Self.self))
        } else {
            self.init(boolean: value)
        }
    }

    @objc(initWithChar:)
    public init(value: Int8) {
        var held = value
        super.init(scalar: &held, size: 1, encoding: "c")
    }

    // An unsigned integer is held as the next wider signed one.
    @objc(initWithUnsignedChar:)
    public init(value: UInt8) {
        var held = Int16(value)
        super.init(scalar: &held, size: 2, encoding: "s")
    }

    @objc(initWithShort:)
    public init(value: Int16) {
        var held = value
        super.init(scalar: &held, size: 2, encoding: "s")
    }

    @objc(initWithUnsignedShort:)
    public init(value: UInt16) {
        var held = Int32(value)
        super.init(scalar: &held, size: 4, encoding: "i")
    }

    @objc(initWithInt:)
    public init(value: Int32) {
        var held = value
        super.init(scalar: &held, size: 4, encoding: "i")
    }

    @objc(initWithUnsignedInt:)
    public init(value: UInt32) {
        var held = Int64(value)
        super.init(scalar: &held, size: 8, encoding: "q")
    }

    @objc(initWithInteger:)
    public init(value: Int) {
        var held = Int64(value)
        super.init(scalar: &held, size: 8, encoding: "q")
    }

    @objc(initWithUnsignedInteger:)
    public init(value: UInt) {
        var held = UInt64(value)
        super.init(scalar: &held, size: 8, encoding: held > UInt64(Int64.max) ? "Q" : "q")
    }

    @objc(initWithLongLong:)
    public init(value: Int64) {
        var held = value
        super.init(scalar: &held, size: 8, encoding: "q")
    }

    @objc(initWithUnsignedLongLong:)
    public init(value: UInt64) {
        var held = value
        super.init(scalar: &held, size: 8, encoding: held > UInt64(Int64.max) ? "Q" : "q")
    }

    // A float that is not a number or is infinite is CoreFoundation's constant for it, which
    // is a double.
    @objc(initWithFloat:)
    public init(value: Float) {
        if value.isFinite {
            var held = value
            super.init(scalar: &held, size: 4, encoding: "f")
        } else {
            var held = Double(value)
            super.init(scalar: &held, size: 8, encoding: "d")
        }
    }

    @objc(initWithDouble:)
    public init(value: Double) {
        var held = value
        super.init(scalar: &held, size: 8, encoding: "d")
    }

    @nonobjc
    public required convenience init(booleanLiteral value: Bool) {
        self.init(value: value)
    }

    @nonobjc
    public required convenience init(floatLiteral value: Double) {
        self.init(value: value)
    }

    @nonobjc
    public required convenience init(integerLiteral value: Int) {
        self.init(value: value)
    }

    internal var contents: NumberContents {
        switch UInt8(bitPattern: encoding.pointee) {
        case UInt8(ascii: "c"): return .integer(Int64(storage.load(as: Int8.self)))
        case UInt8(ascii: "s"): return .integer(Int64(storage.load(as: Int16.self)))
        case UInt8(ascii: "i"): return .integer(Int64(storage.load(as: Int32.self)))
        case UInt8(ascii: "q"): return .integer(storage.load(as: Int64.self))
        case UInt8(ascii: "Q"): return .unsigned(storage.load(as: UInt64.self))
        case UInt8(ascii: "f"): return .float(storage.load(as: Float.self))
        default: return .double(storage.load(as: Double.self))
        }
    }

    /// Whether this is one of the two Boolean numbers.
    internal var isBoolean: Bool {
        self === NSNumber.yes || self === NSNumber.no
    }

    @objc(boolValue)
    open var boolValue: Bool {
        switch contents {
        case .integer(let value): return value != 0
        case .unsigned: return true
        case .float(let value): return value != 0
        case .double(let value): return value != 0
        }
    }

    // The integers narrower than 64 bits are the low bits of the signed one of 64.
    @objc(charValue)
    open var int8Value: Int8 { Int8(truncatingIfNeeded: int64Value) }

    @objc(unsignedCharValue)
    open var uint8Value: UInt8 { UInt8(truncatingIfNeeded: int64Value) }

    @objc(shortValue)
    open var int16Value: Int16 { Int16(truncatingIfNeeded: int64Value) }

    @objc(unsignedShortValue)
    open var uint16Value: UInt16 { UInt16(truncatingIfNeeded: int64Value) }

    @objc(intValue)
    open var int32Value: Int32 { Int32(truncatingIfNeeded: int64Value) }

    @objc(unsignedIntValue)
    open var uint32Value: UInt32 { UInt32(truncatingIfNeeded: int64Value) }

    @objc(integerValue)
    open var intValue: Int { Int(int64Value) }

    @objc(unsignedIntegerValue)
    open var uintValue: UInt { UInt(uint64Value) }

    /// A floating-point value is cut toward zero and kept within the type; one that is not a
    /// number is 0.
    @objc(longLongValue)
    open var int64Value: Int64 {
        switch contents {
        case .integer(let value): return value
        case .unsigned(let value): return Int64(truncatingIfNeeded: value)
        case .float(let value): return NSNumber.signed(Double(value))
        case .double(let value): return NSNumber.signed(value)
        }
    }

    @objc(unsignedLongLongValue)
    open var uint64Value: UInt64 {
        switch contents {
        case .integer(let value): return UInt64(bitPattern: value)
        case .unsigned(let value): return value
        case .float(let value): return NSNumber.lowWord(Double(value))
        case .double(let value): return NSNumber.lowWord(value)
        }
    }

    @objc(floatValue)
    open var floatValue: Float {
        switch contents {
        case .integer(let value): return Float(value)
        case .unsigned(let value): return Float(Double(value))
        case .float(let value): return value
        case .double(let value): return Float(value)
        }
    }

    @objc(doubleValue)
    open var doubleValue: Double {
        switch contents {
        case .integer(let value): return Double(value)
        case .unsigned(let value): return Double(value)
        case .float(let value): return Double(value)
        case .double(let value): return value
        }
    }

    /// An integer exactly; a floating-point value as the decimal number its string names.
    open var decimalValue: Decimal {
        switch contents {
        case .integer(let value): return Decimal(value)
        case .unsigned(let value): return Decimal(value)
        case .float, .double: return doubleValue.isFinite ? Decimal(string: stringValue) ?? .nan : .nan
        }
    }

    @objc
    open var stringValue: String {
        switch contents {
        case .integer(let value): return String(value)
        case .unsigned(let value): return String(value)
        case .float(let value): return NSNumber.printed(Double(value), significantDigits: 7)
        case .double(let value): return NSNumber.printed(value, significantDigits: 16)
        }
    }

    /// With a locale, the digits `stringValue` has, written as the locale writes a number:
    /// its digits, separators, grouping and signs. A Boolean number, a value printed with an
    /// exponent and one that is not finite stay as `stringValue` has them.
    @objc(descriptionWithLocale:)
    @discardableResult
    open func description(withLocale locale: Any?) -> String {
        let plain = stringValue
        if !isBoolean, let separator = (locale as? [String: Any])?["NSDecimalSeparator"] as? String {
            // The decimal separator of a dictionary replaces the point, and nothing else changes
            // (docs/spec/Foundation/NSSet.md, T5: `t5_locale_dictionary`).
            return plain.split(separator: ".", omittingEmptySubsequences: false).joined(separator: separator)
        }
        guard let locale = (locale as? Locale) ?? (locale as? NSLocale)?.locale, !isBoolean else {
            return plain
        }
        switch contents {
        case .integer(let value):
            return IntegerFormatStyle<Int64>(locale: locale).format(value)
        case .unsigned(let value):
            return IntegerFormatStyle<UInt64>(locale: locale).format(value)
        case .float, .double:
            let digits = plain.utf8.drop(while: { $0 == UInt8(ascii: "-") })
            guard digits.allSatisfy({ $0 == UInt8(ascii: ".") || ($0 >= UInt8(ascii: "0") && $0 <= UInt8(ascii: "9")) }) else {
                return plain
            }
            let fraction = digits.firstIndex(of: UInt8(ascii: ".")).map { digits.distance(from: $0, to: digits.endIndex) - 1 } ?? 0
            // A decimal number holds those digits exactly but has no negative zero.
            guard doubleValue != 0, let decimal = Decimal(string: plain) else {
                return FloatingPointFormatStyle<Double>(locale: locale).precision(.fractionLength(fraction)).format(doubleValue)
            }
            return Decimal.FormatStyle(locale: locale).precision(.fractionLength(fraction)).format(decimal)
        }
    }

    /// Two integers are compared exactly. With a floating-point number on either side both are
    /// compared as doubles; a value that is not a number equals another such value and is below
    /// every number.
    @discardableResult
    open func compare(_ otherNumber: NSNumber) -> ComparisonResult {
        func ordered<T: Comparable>(_ left: T, _ right: T) -> ComparisonResult {
            left < right ? .orderedAscending : (right < left ? .orderedDescending : .orderedSame)
        }
        switch (contents, otherNumber.contents) {
        case (.integer(let left), .integer(let right)): return ordered(left, right)
        case (.unsigned(let left), .unsigned(let right)): return ordered(left, right)
        case (.integer, .unsigned): return .orderedAscending
        case (.unsigned, .integer): return .orderedDescending
        default:
            let (left, right) = (doubleValue, otherNumber.doubleValue)
            if left.isNaN || right.isNaN {
                return left.isNaN ? (right.isNaN ? .orderedSame : .orderedAscending) : .orderedDescending
            }
            return ordered(left, right)
        }
    }

    @objc(isEqualToNumber:)
    @discardableResult
    open func isEqual(to number: NSNumber) -> Bool {
        self === number || compare(number) == .orderedSame
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let number = object as? NSNumber else {
            return false
        }
        return isEqual(to: number)
    }

    /// CoreFoundation's hash of a number: of the integer for the three narrow types, and of the
    /// value as a double for the others. An integer is its magnitude times a factor; a double is
    /// that of its nearest integer plus what remains of it, scaled to the width of the hash.
    open override var hash: Int {
        let factor: UInt = 2_654_435_761
        switch UInt8(bitPattern: encoding.pointee) {
        case UInt8(ascii: "c"), UInt8(ascii: "s"), UInt8(ascii: "i"):
            return Int(bitPattern: UInt(int32Value.magnitude) &* factor)
        default:
            let magnitude = doubleValue.magnitude
            let nearest = (magnitude + 0.5).rounded(.down)
            let width = 18_446_744_073_709_551_616.0
            let whole = nearest.truncatingRemainder(dividingBy: width)
            var hash = factor &* (whole.isFinite ? UInt(whole) : 0)
            let fraction = (magnitude - nearest) * width
            if fraction < 0 {
                hash = hash &- UInt(-fraction)
            } else if fraction > 0 {
                hash = hash &+ UInt(fraction)
            }
            return Int(bitPattern: hash)
        }
    }

    internal override func describe() -> String {
        stringValue
    }

    /// `value` as the C library prints it with `%0.<digits>g`; a value that is not a number
    /// has no sign.
    private static func printed(_ value: Double, significantDigits: Int) -> String {
        value.isNaN ? "nan" : String(format: "%0.\(significantDigits)g", value)
    }

    /// `value` cut toward zero, within the signed integer of 64 bits.
    private static func signed(_ value: Double) -> Int64 {
        if value.isNaN {
            return 0
        }
        if value >= 9_223_372_036_854_775_808.0 {
            return .max
        }
        return value <= -9_223_372_036_854_775_808.0 ? .min : Int64(value)
    }

    /// `value` within the unsigned integer of 64 bits, cut toward zero.
    private static func unsigned(_ value: Double) -> UInt64 {
        if value.isNaN || value <= 0 {
            return 0
        }
        return value >= 18_446_744_073_709_551_616.0 ? .max : UInt64(value)
    }

    /// The low 64 bits of `value` as CoreFoundation makes a signed integer of 128 bits of it:
    /// the high word is the floor of the value over 2^64, and the low word what is left. A
    /// value without a fraction and of a magnitude below 2^55 is the bits of that integer (A14).
    private static func lowWord(_ value: Double) -> UInt64 {
        if let whole = Int64(exactly: value), whole.magnitude < 1 << 55 {
            return UInt64(bitPattern: whole)
        }
        let limit = 170_141_183_460_469_231_731_687_303_715_884_105_728.0
        if value < -limit {
            return 0
        }
        if value >= limit {
            return .max
        }
        let width = 18_446_744_073_709_551_616.0
        let high = (value / width).rounded(.down)
        return unsigned(value - high * width)
    }
}

extension NSNumber: ExpressibleByBooleanLiteral, ExpressibleByFloatLiteral, ExpressibleByIntegerLiteral {}

extension NSNumber {
    /// `value` when a number made of it equals this one, as the published overlay decides
    /// whether an integer type holds a number exactly (swiftlang/swift, swift-5.4-RELEASE,
    /// stdlib/public/Darwin/Foundation/NSNumber.swift).
    internal func exact<T>(_ value: T, _ made: (T) -> NSNumber) -> T? {
        made(value).isEqual(to: self) ? value : nil
    }

    /// This number as a double when that loses nothing, by the same file: an integer of 64
    /// bits must be exact, and every other type fits.
    internal var exactDouble: Double? {
        switch contents {
        case .integer(let value): return Double(exactly: value)
        case .unsigned(let value): return Double(exactly: value)
        case .float, .double: return doubleValue.isNaN ? nil : doubleValue
        }
    }

    /// This number as a Boolean when it is one of the two Boolean numbers or equals 0 or 1.
    internal var exactBool: Bool? {
        if self === NSNumber.yes || NSNumber(value: 1 as Int).isEqual(to: self) {
            return true
        }
        return self === NSNumber.no || NSNumber(value: 0 as Int).isEqual(to: self) ? false : nil
    }
}

extension Int {
    public init(truncating number: NSNumber) {
        self = number.intValue
    }

    public init?(exactly number: NSNumber) {
        guard let value = number.exact(number.intValue, { NSNumber(value: $0) }) else {
            return nil
        }
        self = value
    }

    @available(swift, deprecated: 4, renamed: "init(truncating:)")
    public init(_ number: NSNumber) {
        self = number.intValue
    }
}

extension Double {
    public init(truncating number: NSNumber) {
        self = number.doubleValue
    }

    public init?(exactly number: NSNumber) {
        guard let value = number.exactDouble else {
            return nil
        }
        self = value
    }

    @available(swift, deprecated: 4, renamed: "init(truncating:)")
    public init(_ number: NSNumber) {
        self = number.doubleValue
    }
}

extension Bool {
    public init(truncating number: NSNumber) {
        self = number.boolValue
    }

    public init?(exactly number: NSNumber) {
        guard let value = number.exactBool else {
            return nil
        }
        self = value
    }

    @available(swift, deprecated: 4, renamed: "init(truncating:)")
    public init(_ number: NSNumber) {
        self = number.boolValue
    }
}
