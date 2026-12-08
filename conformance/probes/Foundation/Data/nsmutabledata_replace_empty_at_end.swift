// SPDX-License-Identifier: Apache-2.0
// Unspecified (N3): an empty range at the end, (3, 0) of three bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_replace_empty_at_end(_ r: Recorder) {
    let m = NSMutableData(bytes: [1, 2, 3] as [UInt8], length: 3)
    m.replaceBytes(in: NSRange(location: 3, length: 0), withBytes: [7] as [UInt8])
    r.record("length", m.length)
    r.record("bytes", Array(UnsafeRawBufferPointer(start: m.bytes, count: m.length)))
}
