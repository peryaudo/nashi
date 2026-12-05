// SPDX-License-Identifier: Apache-2.0
// B2: an NSArray of the Ints 1, 2, 3 cast as? [AnyObject]: nil or not, and the count.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift integers.
private func nums(_ v: [Int]) -> NSArray { NSArray(array: v) }

func probe_Foundation_NSArray_b2_ints_to_anyobject(_ r: Recorder) {
    let a: NSArray = nums([1, 2, 3])
    let x = a as? [AnyObject]
    r.record("is_nil", x == nil)
    r.record("count", x?.count)
}
