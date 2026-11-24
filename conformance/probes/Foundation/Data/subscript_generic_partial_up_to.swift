// SPDX-License-Identifier: Apache-2.0
// The generic subscript with a range that has no lower bound starts at startIndex.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_generic_partial_up_to(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let s = d[..<2]
    r.record("bytes", Array(s))
    r.record("startIndex", s.startIndex)
}
