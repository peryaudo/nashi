// SPDX-License-Identifier: Apache-2.0
// The generic subscript with a range that has no upper bound ends at endIndex.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_generic_partial_from(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let s = d[3...]
    r.record("bytes", Array(s))
    r.record("endIndex", s.endIndex)
}
