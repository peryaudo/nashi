// SPDX-License-Identifier: Apache-2.0
// Unspecified (N1): a mutable object built from a nil pointer and length 0, then appended to.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_init_nil_zero_length_append(_ r: Recorder) {
    let m = NSMutableData(bytes: nil, length: 0)
    r.record("lengthBefore", m.length)
    m.append([7, 8] as [UInt8], length: 2)
    r.record("lengthAfter", m.length)
    r.record("bytes", Array(UnsafeRawBufferPointer(start: m.bytes, count: m.length)))
}
