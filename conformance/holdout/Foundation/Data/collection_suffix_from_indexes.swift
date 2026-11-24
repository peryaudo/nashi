// SPDX-License-Identifier: Apache-2.0
// suffix(from:) and prefix(upTo:) on a slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_suffix_from_indexes(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let s = d[1..<5]
    let a = s.suffix(from: 3)
    let b = s.prefix(upTo: 3)
    r.record("suffixBounds", [a.startIndex, a.endIndex])
    r.record("prefixBounds", [b.startIndex, b.endIndex])
}
