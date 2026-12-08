// SPDX-License-Identifier: Apache-2.0
// Interaction: bytes reads the content after an append.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_bytes_after_append(_ r: Recorder) {
    let m = NSMutableData(bytes: [1, 2] as [UInt8], length: 2)
    m.append([3, 4] as [UInt8], length: 2)
    r.record("bytes", Array(UnsafeRawBufferPointer(start: m.bytes, count: m.length)))
}
