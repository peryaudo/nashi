// SPDX-License-Identifier: Apache-2.0
// Normal: 300 bytes appended to one byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_append_large(_ r: Recorder) {
    let m = NSMutableData(bytes: [1] as [UInt8], length: 1)
    let a = (0..<300).map { UInt8($0 % 256) }
    m.append(a, length: 300)
    let all = Array(UnsafeRawBufferPointer(start: m.bytes, count: m.length))
    r.record("length", m.length)
    r.record("first", Int(all[0]))
    r.record("second", Int(all[1]))
    r.record("last", Int(all[300]))
}
