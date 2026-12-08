// SPDX-License-Identifier: Apache-2.0
// Unspecified (N4): an append with a length of 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_append_zero_length(_ r: Recorder) {
    let m = NSMutableData(bytes: [1, 2] as [UInt8], length: 2)
    m.append([9] as [UInt8], length: 0)
    r.record("length", m.length)
    r.record("bytes", Array(UnsafeRawBufferPointer(start: m.bytes, count: m.length)))
}
