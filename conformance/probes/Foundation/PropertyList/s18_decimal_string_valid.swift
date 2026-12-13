// SPDX-License-Identifier: Apache-2.0
// NSDecimalNumber(string:) of "12.5": the decimal value, its double and its XML element when written.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_s18_decimal_string_valid(_ r: Recorder) {
    let n = NSDecimalNumber(string: "12.5")
    r.record("double", n.doubleValue)
    r.record("is_nan", n.decimalValue.isNaN)
    r.record("description", n.description)
}
