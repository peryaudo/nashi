// SPDX-License-Identifier: Apache-2.0
// The C functions and constants of NSDecimal that Apple's Foundation declares beside `Decimal`
// and the vendored swift-foundation leaves to the framework build, and the two enumerations of
// `NSDecimalNumber` they name (docs/spec/Foundation/Decimal.md):
// https://developer.apple.com/documentation/foundation/decimal ("Performing arithmetic using
// references", "Getting particular decimals", "Converting between decimals and strings",
// "Comparing decimals") and the function pages it links.

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials

extension NSDecimalNumber {
    public typealias RoundingMode = Decimal.RoundingMode
    public typealias CalculationError = Decimal.CalculationError
}

extension NSLocale {
    public struct Key: RawRepresentable, Hashable, Sendable {
        public let rawValue: String

        public init(rawValue: String) {
            self.rawValue = rawValue
        }

        public static let decimalSeparator = Key(rawValue: "kCFLocaleDecimalSeparatorKey")
    }
}

// Foundation/Decimal/nsdecimalstring_dictionary_typed_and_raw_value records
// that the typed key and its raw string address the same AnyHashable entry.
@_spi(Nashi) extension NSLocale.Key: _HasCustomAnyHashableRepresentation {
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(rawValue)
    }
}

public var NSDecimalMaxSize: Int32 {
    Int32(MemoryLayout<Decimal.Mantissa>.size / MemoryLayout<UInt16>.stride)
}

public var NSDecimalNoScale: Int32 {
    Int32(Int16.max)
}

public func NSDecimalCopy(_ destination: UnsafeMutablePointer<Decimal>, _ source: UnsafePointer<Decimal>) {
    destination.pointee = source.pointee
}

public func NSDecimalCompact(_ number: UnsafeMutablePointer<Decimal>) {
    _NSDecimalCompact(number)
}

public func NSDecimalAdd(
    _ result: UnsafeMutablePointer<Decimal>,
    _ leftOperand: UnsafePointer<Decimal>,
    _ rightOperand: UnsafePointer<Decimal>,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    _NSDecimalAdd(result, leftOperand, rightOperand, roundingMode)
}

public func NSDecimalSubtract(
    _ result: UnsafeMutablePointer<Decimal>,
    _ leftOperand: UnsafePointer<Decimal>,
    _ rightOperand: UnsafePointer<Decimal>,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    _NSDecimalSubtract(result, leftOperand, rightOperand, roundingMode)
}

public func NSDecimalMultiply(
    _ result: UnsafeMutablePointer<Decimal>,
    _ leftOperand: UnsafePointer<Decimal>,
    _ rightOperand: UnsafePointer<Decimal>,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    _NSDecimalMultiply(result, leftOperand, rightOperand, roundingMode)
}

public func NSDecimalDivide(
    _ result: UnsafeMutablePointer<Decimal>,
    _ leftOperand: UnsafePointer<Decimal>,
    _ rightOperand: UnsafePointer<Decimal>,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    _NSDecimalDivide(result, leftOperand, rightOperand, roundingMode)
}

public func NSDecimalPower(
    _ result: UnsafeMutablePointer<Decimal>,
    _ number: UnsafePointer<Decimal>,
    _ power: Int,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    _NSDecimalPower(result, number, power, roundingMode)
}

public func NSDecimalMultiplyByPowerOf10(
    _ result: UnsafeMutablePointer<Decimal>,
    _ number: UnsafePointer<Decimal>,
    _ power: Int16,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    _NSDecimalMultiplyByPowerOf10(result, number, power, roundingMode)
}

public func NSDecimalRound(
    _ result: UnsafeMutablePointer<Decimal>,
    _ number: UnsafePointer<Decimal>,
    _ scale: Int,
    _ roundingMode: NSDecimalNumber.RoundingMode
) {
    _NSDecimalRound(result, number, scale, roundingMode)
}

public func NSDecimalNormalize(
    _ number1: UnsafeMutablePointer<Decimal>,
    _ number2: UnsafeMutablePointer<Decimal>,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    _NSDecimalNormalize(number1, number2, roundingMode)
}

public func NSDecimalCompare(_ leftOperand: UnsafePointer<Decimal>, _ rightOperand: UnsafePointer<Decimal>) -> ComparisonResult {
    _NSDecimalCompare(leftOperand, rightOperand)
}

public func NSDecimalString(_ dcm: UnsafePointer<Decimal>, _ locale: Any?) -> String {
    if let locale = locale as? NSLocale {
        return _NSDecimalString(dcm, locale.locale)
    }
    if let dictionary = locale as? [AnyHashable: Any] {
        let key = NSLocale.Key.decimalSeparator
        let separator = (dictionary[key] as? String)
            ?? (dictionary["NSDecimalSeparator"] as? String)
        if let separator {
            return dcm.pointee._toString(withDecimalSeparator: separator)
        }
    }
    return _NSDecimalString(dcm, locale)
}
