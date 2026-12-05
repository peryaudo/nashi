// SPDX-License-Identifier: Apache-2.0
// B2: an NSArray of 1 and "a" cast as? [String]: nil or not, and the count.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b2_int_string_to_string(_ r: Recorder) {
    let a: NSArray = NSArray(array: [1, "a"] as [Any])
    let x = a as? [String]
    r.record("is_nil", x == nil)
    r.record("count", x?.count)
}
