// SPDX-License-Identifier: Apache-2.0
// Interaction: contains and firstIndex(of:) on a slice give the parent's index.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_contains_and_index(_ r: Recorder) {
    let d = Data([4, 5, 6, 5])
    let s = d[1...]
    r.record("contains", s.contains(6))
    r.record("firstIndex", s.firstIndex(of: 5))
    r.record("lastIndex", s.lastIndex(of: 5))
}
