// SPDX-License-Identifier: Apache-2.0
// One UInt64 gives eight bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_buffer_uint64(_ r: Recorder) {
    let source: [UInt64] = [0x0102030405060708]
    let d = source.withUnsafeBufferPointer { Data(buffer: $0) }
    r.record("bytes", Array(d))
}
