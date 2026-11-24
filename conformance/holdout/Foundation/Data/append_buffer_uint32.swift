// SPDX-License-Identifier: Apache-2.0
// One UInt32 appends four bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_buffer_uint32(_ r: Recorder) {
    var d = Data()
    let source: [UInt32] = [0x04030201]
    source.withUnsafeBufferPointer { d.append($0) }
    r.record("bytes", Array(d))
}
