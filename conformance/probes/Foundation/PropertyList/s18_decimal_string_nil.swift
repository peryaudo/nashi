// SPDX-License-Identifier: Apache-2.0
// NSDecimalNumber(string:) of nil: whether the value is NaN.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_s18_decimal_string_nil(_ r: Recorder) {
    let n = NSDecimalNumber(string: nil)
    r.record("is_nan", n.decimalValue.isNaN)
    r.record("description", n.description)
}
