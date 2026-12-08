// SPDX-License-Identifier: Apache-2.0
// Unspecified (N1): whether bytes is a null pointer for NSMutableData(bytes:length:) with a non-nil pointer and length 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_bytes_length_zero_nonnil_pointer(_ r: Recorder) {
    let source: [UInt8] = [1, 2, 3]
    let m = NSMutableData(bytes: source, length: 0)
    r.record("length", m.length)
    r.record("bytesIsNull", UInt(bitPattern: m.bytes) == 0)
    m.append([4] as [UInt8], length: 1)
    r.record("lengthAfterAppend", m.length)
}
