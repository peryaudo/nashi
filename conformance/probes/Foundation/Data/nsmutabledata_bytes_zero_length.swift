// SPDX-License-Identifier: Apache-2.0
// Unspecified (N1): whether bytes is a null pointer for NSMutableData().
import Foundation
import ProbeKit

func probe_Foundation_Data_nsmutabledata_bytes_zero_length(_ r: Recorder) {
    let m = NSMutableData()
    r.record("length", m.length)
    r.record("bytesIsNull", UInt(bitPattern: m.bytes) == 0)
}
