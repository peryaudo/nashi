// SPDX-License-Identifier: Apache-2.0
// Unspecified (N11): whether two 120-byte buffers that differ only at index 100 hash alike.
import Foundation
import ProbeKit

func probe_Foundation_Data_hash_120_differ_at_100(_ r: Recorder) {
    let a = Data(repeating: 1, count: 120)
    var b = a
    b[100] = 2
    r.record("sameHash", a.hashValue == b.hashValue)
    r.record("equal", a == b)
}
