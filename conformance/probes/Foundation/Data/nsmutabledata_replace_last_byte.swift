// SPDX-License-Identifier: Apache-2.0
// Boundary (N3): the range (2, 1), the last byte of three.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_replace_last_byte(_ r: Recorder) {
    let m = NSMutableData(bytes: [1, 2, 3] as [UInt8], length: 3)
    m.replaceBytes(in: NSRange(location: 2, length: 1), withBytes: [7] as [UInt8])
    r.record("length", m.length)
    r.record("bytes", Array(UnsafeRawBufferPointer(start: m.bytes, count: m.length)))
}
