// SPDX-License-Identifier: Apache-2.0
// Unspecified (N3): the range (1, 2) of three bytes replaced by two bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_replace_inside(_ r: Recorder) {
    let m = NSMutableData(bytes: [1, 2, 3] as [UInt8], length: 3)
    m.replaceBytes(in: NSRange(location: 1, length: 2), withBytes: [8, 9] as [UInt8])
    r.record("length", m.length)
    r.record("bytes", Array(UnsafeRawBufferPointer(start: m.bytes, count: m.length)))
}
