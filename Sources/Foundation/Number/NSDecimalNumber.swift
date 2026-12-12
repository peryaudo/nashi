// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsdecimalnumber
// NumberFormatter returns a decimal rendering of the parsed number
// (generatesDecimalNumbers_precision, generatesDecimalNumbers_true_parses).

import ObjectiveC
import FoundationEssentials

@objc(NSDecimalNumber)
open class NSDecimalNumber: NSNumber, @unchecked Sendable {
    private var decimal: Decimal?

    public convenience init(string numberValue: String?) {
        let value = numberValue.flatMap { Decimal(string: $0) } ?? .nan
        self.init(value: Double(value.description) ?? .nan)
        decimal = value
    }

    open class var notANumber: NSDecimalNumber {
        NSDecimalNumber(value: Double.nan)
    }

    open override var decimalValue: Decimal {
        decimal ?? super.decimalValue
    }

    open override var stringValue: String {
        decimal?.description ?? Decimal(string: super.stringValue)?.description ?? super.stringValue
    }
}
