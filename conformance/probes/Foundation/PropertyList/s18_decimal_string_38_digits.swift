// SPDX-License-Identifier: Apache-2.0
// NSDecimalNumber(string:) of 38 nines: the description and the value as a double.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_s18_decimal_string_38_digits(_ r: Recorder) {
    let n = NSDecimalNumber(string: "99999999999999999999999999999999999999")
    r.record("description", n.description)
    r.record("double", n.doubleValue)
    r.record("is_nan", n.decimalValue.isNaN)
}
