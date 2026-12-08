// SPDX-License-Identifier: Apache-2.0
// Boundary: a length shorter than the source takes only that many bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_init_bytes_length_partial(_ r: Recorder) {
    let n = NSData(bytes: [1, 2, 3, 4] as [UInt8], length: 2)
    r.record("length", n.length)
    r.record("bytes", Array(UnsafeRawBufferPointer(start: n.bytes, count: n.length)))
}
