// SPDX-License-Identifier: Apache-2.0
// Interaction: prefix and suffix are slices with the parent's indexes.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_prefix_suffix_indexes(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let p = d.prefix(2)
    let s = d.suffix(2)
    r.record("prefixBounds", [p.startIndex, p.endIndex])
    r.record("suffixBounds", [s.startIndex, s.endIndex])
}
