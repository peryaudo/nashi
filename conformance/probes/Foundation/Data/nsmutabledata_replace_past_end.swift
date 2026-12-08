// SPDX-License-Identifier: Apache-2.0
// Unspecified (N3): a range that starts inside and ends past the end, (2, 3) of three bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_replace_past_end(_ r: Recorder) {
    let m = NSMutableData(bytes: [1, 2, 3] as [UInt8], length: 3)
    m.replaceBytes(in: NSRange(location: 2, length: 3), withBytes: [7, 8, 9] as [UInt8])
    r.record("length", m.length)
    r.record("bytes", Array(UnsafeRawBufferPointer(start: m.bytes, count: m.length)))
}
