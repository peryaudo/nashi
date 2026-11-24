// SPDX-License-Identifier: Apache-2.0
// The mutable span of a slice counts from 0; the parent is left alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_mutable_span_of_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    var slice = d[2...]
    do {
        var s = slice.mutableSpan
        s[1] = 40
    }
    r.record("slice", Array(slice))
    r.record("parent", Array(d))
}
