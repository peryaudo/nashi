// SPDX-License-Identifier: Apache-2.0
// O2: contains, union, intersection and subtracting of two option values (raw values).
import Foundation
import ProbeKit

func probe_Foundation_NSArray_o2_set_algebra(_ r: Recorder) {
    let x: NSBinarySearchingOptions = [.firstEqual, .insertionIndex]
    let y: NSBinarySearchingOptions = [.lastEqual, .insertionIndex]
    r.record("contains", [x.contains(.firstEqual), x.contains(.lastEqual)])
    r.record("union_is_all", x.union(y) == [.firstEqual, .lastEqual, .insertionIndex])
    r.record("intersection_is_insertion", x.intersection(y) == .insertionIndex)
    r.record("subtracting_is_first", x.subtracting(y) == .firstEqual)
}
