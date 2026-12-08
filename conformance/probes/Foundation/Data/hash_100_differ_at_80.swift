// SPDX-License-Identifier: Apache-2.0
// Unspecified (N11): whether two 100-byte buffers that differ only at index 80 hash alike.
import Foundation
import ProbeKit

func probe_Foundation_Data_hash_100_differ_at_80(_ r: Recorder) {
    let a = Data(repeating: 1, count: 100)
    var b = a
    b[80] = 2
    r.record("sameHash", a.hashValue == b.hashValue)
    r.record("equal", a == b)
}
