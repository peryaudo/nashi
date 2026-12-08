// SPDX-License-Identifier: Apache-2.0
// Unspecified (N1): whether bytes is a null pointer for NSMutableData(bytes: nil, length: 0).
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_bytes_nil_zero_length(_ r: Recorder) {
    let m = NSMutableData(bytes: nil, length: 0)
    r.record("length", m.length)
    r.record("bytesIsNull", UInt(bitPattern: m.bytes) == 0)
}
