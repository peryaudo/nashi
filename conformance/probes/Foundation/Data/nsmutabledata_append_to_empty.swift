// SPDX-License-Identifier: Apache-2.0
// Unspecified (N4): three bytes appended to an empty NSMutableData.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_append_to_empty(_ r: Recorder) {
    let m = NSMutableData()
    m.append([1, 2, 3] as [UInt8], length: 3)
    r.record("length", m.length)
    r.record("bytes", Array(UnsafeRawBufferPointer(start: m.bytes, count: m.length)))
}
