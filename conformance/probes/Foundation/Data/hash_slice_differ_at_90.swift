// SPDX-License-Identifier: Apache-2.0
// Unspecified (N11): the slice 10..<110 of 200 bytes against the same slice with index 90 changed.
import Foundation
import ProbeKit

func probe_Foundation_Data_hash_slice_differ_at_90(_ r: Recorder) {
    let a = Data(repeating: 1, count: 200)
    var b = a
    b[90] = 2
    let sa = a[10..<110]
    let sb = b[10..<110]
    r.record("sameHash", sa.hashValue == sb.hashValue)
    r.record("equal", sa == sb)
}
