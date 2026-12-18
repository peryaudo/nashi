// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsdecimalnumber
// https://developer.apple.com/documentation/foundation/nsdecimalnumber/init(string:)
// PropertyList.md V8, W9 and R6. Keep the decimal for decimalValue and give the
// property-list writers the binary64 representation of the number.

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials
import FoundationInternationalization

@objc(NSDecimalNumber)
open class NSDecimalNumber: NSNumber, @unchecked Sendable {
    // docs/spec/Foundation/NSCoding.md, Y15. This archive class opts in to secure decoding.
    open override class var supportsSecureCoding: Bool { true }

    private var decimal: Decimal?

    open class var notANumber: NSDecimalNumber {
        NSDecimalNumber(decimal: .nan)
    }

    // NumberFormatter.md: generatesDecimalNumbers_precision, generatesDecimalNumbers_true_parses.
    open override var stringValue: String {
        decimal?.description ?? Decimal(string: super.stringValue)?.description ?? super.stringValue
    }

    public convenience init(string numberValue: String?) {
        self.init(decimal: numberValue.flatMap { Decimal(string: $0) } ?? .nan)
    }

    public convenience init(mantissa: UInt64, exponent: Int16, isNegative: Bool) {
        self.init(decimal: Decimal(mantissa: mantissa, exponent: exponent, isNegative: isNegative))
    }

    internal convenience init(decimal value: Decimal) {
        self.init(value: value._doubleValue)
        decimal = value
    }

    open override var decimalValue: Decimal { decimal ?? super.decimalValue }

    // Foundation/JSONSerialization U6. Preserve the decimal's integer conversion.
    open override var int64Value: Int64 { decimal?._int64Value ?? super.int64Value }
    open override var uint64Value: UInt64 { decimal?._uint64Value ?? super.uint64Value }

    // NumberFormatter.md, Decimal number arithmetic extension. The Decimal
    // routines preserve the full mantissa and the observed exponent behavior.
    open func adding(_ decimalNumber: NSDecimalNumber) -> NSDecimalNumber {
        calculate(with: decimalNumber, using: NSDecimalAdd)
    }

    open func subtracting(_ decimalNumber: NSDecimalNumber) -> NSDecimalNumber {
        calculate(with: decimalNumber, using: NSDecimalSubtract)
    }

    open func multiplying(by decimalNumber: NSDecimalNumber) -> NSDecimalNumber {
        calculate(with: decimalNumber, using: NSDecimalMultiply)
    }

    open func dividing(by decimalNumber: NSDecimalNumber) -> NSDecimalNumber {
        calculate(with: decimalNumber, using: NSDecimalDivide)
    }

    private func calculate(
        with other: NSDecimalNumber,
        using operation: (UnsafeMutablePointer<Decimal>, UnsafePointer<Decimal>,
                          UnsafePointer<Decimal>, RoundingMode) -> CalculationError
    ) -> NSDecimalNumber {
        var lhs = decimalValue
        var rhs = other.decimalValue
        var result = Decimal()
        switch operation(&result, &lhs, &rhs, .plain) {
        case .noError, .lossOfPrecision:
            return NSDecimalNumber(decimal: result)
        case .overflow:
            preconditionFailure("NSDecimalNumberOverflowException")
        case .underflow:
            preconditionFailure("NSDecimalNumberUnderflowException")
        case .divideByZero:
            preconditionFailure("NSDecimalNumberDivideByZeroException")
        @unknown default:
            preconditionFailure("Unexpected decimal calculation error")
        }
    }

    // PropertyList.md S18. Printing the binary64 value loses significant digits.
    internal override func describe() -> String {
        decimal?.description ?? super.describe()
    }
}
