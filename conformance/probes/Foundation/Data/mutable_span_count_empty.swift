// SPDX-License-Identifier: Apache-2.0
// Boundary: the mutable span of an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_mutable_span_count_empty(_ r: Recorder) {
    var d = Data()
    var n = -1
    do {
        let s = d.mutableSpan
        n = s.count
    }
    r.record("count", n)
}
