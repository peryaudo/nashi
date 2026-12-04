// SPDX-License-Identifier: Apache-2.0
// Q6: copy() of a dictionary bridged from a Swift dictionary: whether it is the same object, and its count.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_q6_copy_bridged(_ r: Recorder) {
    let d = (["a": 1, "b": 2] as [String: Int]) as NSDictionary
    let c = d.copy() as AnyObject
    r.record("identical", c === d)
    r.record("count", (c as? NSDictionary)?.count)
}
