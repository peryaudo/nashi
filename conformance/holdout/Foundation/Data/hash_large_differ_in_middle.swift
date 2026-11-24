// SPDX-License-Identifier: Apache-2.0
// Two 200-byte buffers that differ only in byte 150: whether they hash alike.
import Foundation
import ProbeKit

func probe_Foundation_Data_hash_large_differ_in_middle(_ r: Recorder) {
    let a = Data(repeating: 1, count: 200)
    var b = a
    b[150] = 2
    r.record("sameHash", a.hashValue == b.hashValue)
}
