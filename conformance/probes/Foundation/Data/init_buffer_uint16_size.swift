// SPDX-License-Identifier: Apache-2.0
// The size is the element count times the element's size: three UInt16 give six bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_buffer_uint16_size(_ r: Recorder) {
    let source: [UInt16] = [0x0102, 0x0304, 0x0506]
    let d = source.withUnsafeBufferPointer { Data(buffer: $0) }
    r.record("count", d.count)
    r.record("bytes", Array(d))
}
