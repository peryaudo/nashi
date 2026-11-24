// SPDX-License-Identifier: Apache-2.0
// mutableSpan writes into the data.
import Foundation
import ProbeKit

func probe_Foundation_Data_mutable_span_write(_ r: Recorder) {
    var d = Data([1, 2, 3])
    do {
        var s = d.mutableSpan
        s[1] = 9
    }
    r.record("bytes", Array(d))
}
