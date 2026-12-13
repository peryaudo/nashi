// SPDX-License-Identifier: Apache-2.0
// NSDecimalNumber(string:) of "-0.125": the double, the description and NaN-ness.
import Foundation
import ProbeKit

func probe_Foundation_PropertyList_s18_decimal_string_negative_fraction(_ r: Recorder) {
    let n = NSDecimalNumber(string: "-0.125")
    r.record("double", n.doubleValue)
    r.record("description", n.description)
    r.record("is_nan", n.decimalValue.isNaN)
}
