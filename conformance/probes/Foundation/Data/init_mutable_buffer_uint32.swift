// SPDX-License-Identifier: Apache-2.0
// Two UInt32 in a mutable buffer give eight bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_mutable_buffer_uint32(_ r: Recorder) {
    var source: [UInt32] = [1, 0x01020304]
    let d = source.withUnsafeMutableBufferPointer { Data(buffer: $0) }
    r.record("bytes", Array(d))
}
