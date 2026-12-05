// SPDX-License-Identifier: Apache-2.0
// O2: contains, union, intersection and subtracting of [.lastEqual] and [.firstEqual, .lastEqual].
import Foundation
import ProbeKit

func probe_Foundation_NSArray_o2_set_algebra_other(_ r: Recorder) {
    let x: NSBinarySearchingOptions = [.lastEqual]
    let y: NSBinarySearchingOptions = [.firstEqual, .lastEqual]
    r.record("contains", [y.contains(.lastEqual), y.contains(.insertionIndex)])
    r.record("union_is_y", x.union(y) == y)
    r.record("intersection_is_last", x.intersection(y) == .lastEqual)
    r.record("subtracting_is_first", y.subtracting(x) == .firstEqual)
}
