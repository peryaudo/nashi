// SPDX-License-Identifier: Apache-2.0
// Boundary (N17): whether two 14-byte NSData objects that differ only in the last byte share a hash.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_hash_14_differ_last(_ r: Recorder) {
    let bytes = [UInt8](repeating: 1, count: 14)
    var other = bytes
    other[13] = 2
    let a = NSData(bytes: bytes, length: 14)
    let b = NSData(bytes: other, length: 14)
    withExtendedLifetime((a, b)) {
        r.record("sameHash", a.hash == b.hash)
        r.record("equal", a.isEqual(b))
    }
}
