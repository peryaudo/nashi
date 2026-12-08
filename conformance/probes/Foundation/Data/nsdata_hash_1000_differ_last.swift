// SPDX-License-Identifier: Apache-2.0
// Unspecified (N17): whether two 1000-byte NSData objects that differ only in the last byte
// share a hash.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_hash_1000_differ_last(_ r: Recorder) {
    let bytes = [UInt8](repeating: 1, count: 1000)
    var other = bytes
    other[999] = 2
    let a = NSData(bytes: bytes, length: 1000)
    let b = NSData(bytes: other, length: 1000)
    withExtendedLifetime((a, b)) {
        r.record("sameHash", a.hash == b.hash)
        r.record("equal", a.isEqual(b))
    }
}
