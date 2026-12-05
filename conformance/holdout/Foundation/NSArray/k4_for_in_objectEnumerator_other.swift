// SPDX-License-Identifier: Apache-2.0
// K4: for x in a.objectEnumerator() on p, q: the elements seen, as texts.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_k4_for_in_objectEnumerator_other(_ r: Recorder) {
    let a = strs(["p", "q"])
    var seen: [String?] = []
    for x in a.objectEnumerator() {
        seen.append(x as? String)
    }
    r.record("seen", seen)
}
