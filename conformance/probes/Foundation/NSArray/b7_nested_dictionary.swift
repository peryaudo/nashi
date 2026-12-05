// SPDX-License-Identifier: Apache-2.0
// B7: [["k": 1]] as NSArray: the element is NSDictionary, and back as? [[String: Int]].
import Foundation
import ProbeKit

func probe_Foundation_NSArray_b7_nested_dictionary(_ r: Recorder) {
    let a = [["k": 1]] as NSArray
    r.record("is_dictionary", a.object(at: 0) is NSDictionary)
    let back = a as? [[String: Int]]
    r.record("back_k", back?.first?["k"])
}
