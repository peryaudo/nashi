// SPDX-License-Identifier: Apache-2.0
// init(buffer:) with a buffer of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_buffer_uint8(_ r: Recorder) {
    let source: [UInt8] = [1, 2, 3, 4]
    let d = source.withUnsafeBufferPointer { Data(buffer: $0) }
    r.record("bytes", Array(d))
}
