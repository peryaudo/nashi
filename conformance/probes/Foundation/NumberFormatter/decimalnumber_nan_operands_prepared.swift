// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_decimalnumber_nan_operands_prepared(_ r: Recorder) {
    let nan = NSDecimalNumber.notANumber
    let finite = NSDecimalNumber(mantissa: 2, exponent: 0, isNegative: false)
    r.record("nanReceiver", [nan.stringValue, nan.decimalValue.description, finite.stringValue, finite.decimalValue.description])
    r.record("nanArgument", [finite.stringValue, finite.decimalValue.description, nan.stringValue, nan.decimalValue.description])
}
