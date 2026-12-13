// SPDX-License-Identifier: Apache-2.0
// NSDecimalNumber(string:) of a number with 40 significant digits: the description.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_s18_decimal_string_40_digits_fraction(_ r: Recorder) {
    let n = NSDecimalNumber(string: "1.234567890123456789012345678901234567890")
    r.record("description", n.description)
    r.record("is_nan", n.decimalValue.isNaN)
}
