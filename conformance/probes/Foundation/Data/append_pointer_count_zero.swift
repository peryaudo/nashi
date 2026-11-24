// SPDX-License-Identifier: Apache-2.0
// Boundary: a count of 0 appends nothing.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_pointer_count_zero(_ r: Recorder) {
    var d = Data([1])
    let source: [UInt8] = [2, 3, 4]
    source.withUnsafeBufferPointer { d.append($0.baseAddress!, count: 0) }
    r.record("bytes", Array(d))
}
