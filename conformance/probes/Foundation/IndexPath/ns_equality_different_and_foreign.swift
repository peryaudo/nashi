// SPDX-License-Identifier: Apache-2.0
// isEqual with different paths and unrelated objects.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_equality_different_and_foreign(_ r: Recorder) {
    let a = NSIndexPath(indexes: [1, 2], length: 2)
    let b = NSIndexPath(indexes: [2, 1], length: 2)
    r.record("a==b", a.isEqual(b))
    r.record("number", a.isEqual(NSNumber(value: 1)))
    r.record("array", a.isEqual(NSArray(array: [1, 2])))
    r.record("nil", a.isEqual(nil))
    r.record("self", a.isEqual(a))
}
