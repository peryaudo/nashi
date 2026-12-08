// SPDX-License-Identifier: Apache-2.0
// Unspecified (N4): three bytes appended to an NSMutableData with content.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_append_to_content(_ r: Recorder) {
    let m = NSMutableData(bytes: [1, 2] as [UInt8], length: 2)
    m.append([3, 4, 5] as [UInt8], length: 3)
    r.record("length", m.length)
    r.record("bytes", Array(UnsafeRawBufferPointer(start: m.bytes, count: m.length)))
}
