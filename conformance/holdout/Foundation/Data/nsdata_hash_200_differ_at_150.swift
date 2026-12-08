// SPDX-License-Identifier: Apache-2.0
// Unspecified (N17), holdout: whether two 200-byte NSData objects that differ only at index 150
// share a hash.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_hash_200_differ_at_150(_ r: Recorder) {
    let bytes = [UInt8](repeating: 3, count: 200)
    var other = bytes
    other[150] = 4
    let a = NSData(bytes: bytes, length: 200)
    let b = NSData(bytes: other, length: 200)
    withExtendedLifetime((a, b)) {
        r.record("sameHash", a.hash == b.hash)
        r.record("equal", a.isEqual(b))
    }
}
