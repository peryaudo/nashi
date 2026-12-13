// SPDX-License-Identifier: Apache-2.0
// NSDecimalNumber(string:) of "-3.75": the double and the description.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_s18_decimal_string_negative(_ r: Recorder) {
    let n = NSDecimalNumber(string: "-3.75")
    r.record("double", n.doubleValue)
    r.record("description", n.description)
    r.record("is_nan", n.decimalValue.isNaN)
}
