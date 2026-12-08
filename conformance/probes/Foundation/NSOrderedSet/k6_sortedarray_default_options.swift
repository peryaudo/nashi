// SPDX-License-Identifier: Apache-2.0
// K: whether s.sortedArray(usingComparator:) with the options left out is accepted.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k6_sortedarray_default_options(_ r: Recorder) {
    let f: () -> Void = {
        let s = NSOrderedSet()
        _ = s.sortedArray(usingComparator: { _, _ in .orderedSame })
    }
    _ = f
    r.record("compiled", true)
}
