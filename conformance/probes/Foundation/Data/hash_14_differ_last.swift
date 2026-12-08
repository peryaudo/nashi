// SPDX-License-Identifier: Apache-2.0
// Unspecified (N11): whether two 14-byte buffers that differ in the last byte hash alike.
import Foundation
import ProbeKit

func probe_Foundation_Data_hash_14_differ_last(_ r: Recorder) {
    let a = Data(repeating: 1, count: 14)
    var b = a
    b[13] = 2
    r.record("sameHash", a.hashValue == b.hashValue)
    r.record("equal", a == b)
}
