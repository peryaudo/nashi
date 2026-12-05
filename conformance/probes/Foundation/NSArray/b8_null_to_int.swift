// SPDX-License-Identifier: Apache-2.0
// B8: [NSNull()] as NSArray cast as? [Int] and as? [Int?].
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b8_null_to_int(_ r: Recorder) {
    let a = [NSNull()] as NSArray
    r.record("int_is_nil", (a as? [Int]) == nil)
    let o = a as? [Int?]
    r.record("optional_non_nil", o != nil)
    r.record("element_is_nil", o.map { $0.first! == nil })
}
