// SPDX-License-Identifier: Apache-2.0
// Q3: an array of an NSString against one of an NSMutableString of the same text.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_q3_string_kinds(_ r: Recorder) {
    let a = NSArray(array: [NSString(string: "a")])
    let b = NSArray(array: [NSMutableString(string: "a")])
    r.record("equal", a.isEqual(to: b as! [Any]))
}
