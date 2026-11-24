// SPDX-License-Identifier: Apache-2.0
// Interaction: appending a buffer to a slice keeps the slice's first index.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_buffer_to_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    var s = d[2...]
    let source: [UInt8] = [7]
    source.withUnsafeBufferPointer { s.append($0) }
    r.record("startIndex", s.startIndex)
    r.record("slice", Array(s))
}
