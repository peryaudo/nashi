// SPDX-License-Identifier: Apache-2.0
// Bridging NaN and a 38-digit value to NSDecimalNumber (_bridgeToObjectiveC).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_bridge_to_nsdecimalnumber_nan(_ r: Recorder) {
    let nan = Decimal.nan as NSDecimalNumber
    r.record("nan", nan.stringValue)
    r.record("is_not_a_number", nan == NSDecimalNumber.notANumber)
    let big = dec("12345678901234567890123456789012345678") as NSDecimalNumber
    r.record("big", big.stringValue)
}
