// SPDX-License-Identifier: Apache-2.0
// NSDecimalNumber(string:) of text that is no number: whether the value is NaN.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_s18_decimal_string_invalid(_ r: Recorder) {
    let n = NSDecimalNumber(string: "abc")
    r.record("is_nan", n.decimalValue.isNaN)
    r.record("description", n.description)
}
