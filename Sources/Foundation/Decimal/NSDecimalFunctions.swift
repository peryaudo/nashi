// SPDX-License-Identifier: Apache-2.0
// The C functions and constants of NSDecimal that Apple's Foundation declares beside `Decimal`
// and the vendored swift-foundation leaves to the framework build, and the two enumerations of
// `NSDecimalNumber` they name (docs/spec/Foundation/Decimal.md):
// https://developer.apple.com/documentation/foundation/decimal ("Performing arithmetic using
// references", "Getting particular decimals", "Converting between decimals and strings",
// "Comparing decimals") and the function pages it links.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension NSDecimalNumber {
    public typealias RoundingMode = Decimal.RoundingMode
    public typealias CalculationError = Decimal.CalculationError
}

public var NSDecimalMaxSize: Int32 {
    nashiUnimplemented("NSDecimalMaxSize")
}

public var NSDecimalNoScale: Int32 {
    nashiUnimplemented("NSDecimalNoScale")
}

public func NSDecimalCopy(_ destination: UnsafeMutablePointer<Decimal>, _ source: UnsafePointer<Decimal>) {
    nashiUnimplemented("NSDecimalCopy(_:_:)")
}

public func NSDecimalCompact(_ number: UnsafeMutablePointer<Decimal>) {
    nashiUnimplemented("NSDecimalCompact(_:)")
}

public func NSDecimalAdd(
    _ result: UnsafeMutablePointer<Decimal>,
    _ leftOperand: UnsafePointer<Decimal>,
    _ rightOperand: UnsafePointer<Decimal>,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    nashiUnimplemented("NSDecimalAdd(_:_:_:_:)")
}

public func NSDecimalSubtract(
    _ result: UnsafeMutablePointer<Decimal>,
    _ leftOperand: UnsafePointer<Decimal>,
    _ rightOperand: UnsafePointer<Decimal>,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    nashiUnimplemented("NSDecimalSubtract(_:_:_:_:)")
}

public func NSDecimalMultiply(
    _ result: UnsafeMutablePointer<Decimal>,
    _ leftOperand: UnsafePointer<Decimal>,
    _ rightOperand: UnsafePointer<Decimal>,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    nashiUnimplemented("NSDecimalMultiply(_:_:_:_:)")
}

public func NSDecimalDivide(
    _ result: UnsafeMutablePointer<Decimal>,
    _ leftOperand: UnsafePointer<Decimal>,
    _ rightOperand: UnsafePointer<Decimal>,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    nashiUnimplemented("NSDecimalDivide(_:_:_:_:)")
}

public func NSDecimalPower(
    _ result: UnsafeMutablePointer<Decimal>,
    _ number: UnsafePointer<Decimal>,
    _ power: Int,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    nashiUnimplemented("NSDecimalPower(_:_:_:_:)")
}

public func NSDecimalMultiplyByPowerOf10(
    _ result: UnsafeMutablePointer<Decimal>,
    _ number: UnsafePointer<Decimal>,
    _ power: Int16,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    nashiUnimplemented("NSDecimalMultiplyByPowerOf10(_:_:_:_:)")
}

public func NSDecimalRound(
    _ result: UnsafeMutablePointer<Decimal>,
    _ number: UnsafePointer<Decimal>,
    _ scale: Int,
    _ roundingMode: NSDecimalNumber.RoundingMode
) {
    nashiUnimplemented("NSDecimalRound(_:_:_:_:)")
}

public func NSDecimalNormalize(
    _ number1: UnsafeMutablePointer<Decimal>,
    _ number2: UnsafeMutablePointer<Decimal>,
    _ roundingMode: NSDecimalNumber.RoundingMode
) -> NSDecimalNumber.CalculationError {
    nashiUnimplemented("NSDecimalNormalize(_:_:_:)")
}

public func NSDecimalCompare(_ leftOperand: UnsafePointer<Decimal>, _ rightOperand: UnsafePointer<Decimal>) -> ComparisonResult {
    nashiUnimplemented("NSDecimalCompare(_:_:)")
}

public func NSDecimalString(_ dcm: UnsafePointer<Decimal>, _ locale: Any?) -> String {
    nashiUnimplemented("NSDecimalString(_:_:)")
}
