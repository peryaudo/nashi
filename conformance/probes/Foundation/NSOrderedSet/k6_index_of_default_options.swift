// SPDX-License-Identifier: Apache-2.0
// K: whether s.index(of:inSortedRange:usingComparator:) with the options left out is accepted.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k6_index_of_default_options(_ r: Recorder) {
    let f: () -> Void = {
        let s = NSOrderedSet()
        _ = s.index(of: "a", inSortedRange: NSRange(location: 0, length: 0), usingComparator: { _, _ in .orderedSame })
    }
    _ = f
    r.record("compiled", true)
}
