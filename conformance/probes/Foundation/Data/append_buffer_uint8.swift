// SPDX-License-Identifier: Apache-2.0
// append(_:) with a buffer of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_buffer_uint8(_ r: Recorder) {
    var d = Data([1])
    let source: [UInt8] = [2, 3]
    source.withUnsafeBufferPointer { d.append($0) }
    r.record("bytes", Array(d))
}
