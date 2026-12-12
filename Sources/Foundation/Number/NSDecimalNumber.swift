// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsdecimalnumber
// NumberFormatter returns a decimal rendering of the parsed number
// (generatesDecimalNumbers_precision, generatesDecimalNumbers_true_parses).

import ObjectiveC
import FoundationEssentials

@objc(NSDecimalNumber)
open class NSDecimalNumber: NSNumber, @unchecked Sendable {
    open override var stringValue: String {
        Decimal(string: super.stringValue)?.description ?? super.stringValue
    }
}
