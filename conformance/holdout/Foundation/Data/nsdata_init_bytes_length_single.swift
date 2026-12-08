// SPDX-License-Identifier: Apache-2.0
// Boundary: a length of one byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_init_bytes_length_single(_ r: Recorder) {
    let n = NSData(bytes: [5, 6] as [UInt8], length: 1)
    r.record("length", n.length)
    r.record("bytes", Array(UnsafeRawBufferPointer(start: n.bytes, count: n.length)))
}
