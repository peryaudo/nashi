// SPDX-License-Identifier: Apache-2.0
// Unspecified (N17): whether two 100-byte NSData objects that differ only at index 79 share a hash.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_hash_100_differ_at_79(_ r: Recorder) {
    let bytes = [UInt8](repeating: 1, count: 100)
    var other = bytes
    other[79] = 2
    let a = NSData(bytes: bytes, length: 100)
    let b = NSData(bytes: other, length: 100)
    withExtendedLifetime((a, b)) {
        r.record("sameHash", a.hash == b.hash)
        r.record("equal", a.isEqual(b))
    }
}
