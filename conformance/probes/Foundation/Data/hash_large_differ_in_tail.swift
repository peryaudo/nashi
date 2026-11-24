// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether every byte of a long buffer goes into its hash.
// Two 200-byte buffers that differ only in the last byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_hash_large_differ_in_tail(_ r: Recorder) {
    let a = Data(repeating: 1, count: 200)
    var b = a
    b[199] = 2
    r.record("sameHash", a.hashValue == b.hashValue)
    r.record("equal", a == b)
}
