// SPDX-License-Identifier: Apache-2.0
// Unspecified (N1): whether bytes is a null pointer for NSData() and for NSData(bytes: nil, length: 0).
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_bytes_zero_length(_ r: Recorder) {
    let a = NSData()
    let b = NSData(bytes: nil, length: 0)
    r.record("emptyInitBytesIsNull", UInt(bitPattern: a.bytes) == 0)
    r.record("nilInitBytesIsNull", UInt(bitPattern: b.bytes) == 0)
}
