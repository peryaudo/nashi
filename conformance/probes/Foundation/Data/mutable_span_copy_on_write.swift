// SPDX-License-Identifier: Apache-2.0
// Interaction: writing through the mutable span of a copy leaves the first value alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_mutable_span_copy_on_write(_ r: Recorder) {
    let d = Data([1, 2, 3])
    var e = d
    do {
        var s = e.mutableSpan
        s[0] = 7
    }
    r.record("original", Array(d))
    r.record("copy", Array(e))
}
