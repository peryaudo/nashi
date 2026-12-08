// SPDX-License-Identifier: Apache-2.0
// Normal: the range (0, 3) of three bytes replaced by three bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_replace_whole(_ r: Recorder) {
    let m = NSMutableData(bytes: [1, 2, 3] as [UInt8], length: 3)
    m.replaceBytes(in: NSRange(location: 0, length: 3), withBytes: [4, 5, 6] as [UInt8])
    r.record("length", m.length)
    r.record("bytes", Array(UnsafeRawBufferPointer(start: m.bytes, count: m.length)))
}
