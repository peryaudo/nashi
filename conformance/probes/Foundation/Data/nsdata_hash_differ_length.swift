// SPDX-License-Identifier: Apache-2.0
// Unspecified (N17): whether NSData objects of 100 and 101 bytes, the longer one the shorter
// with one more byte of 1, share a hash.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_hash_differ_length(_ r: Recorder) {
    let a = NSData(bytes: [UInt8](repeating: 1, count: 100), length: 100)
    let b = NSData(bytes: [UInt8](repeating: 1, count: 101), length: 101)
    withExtendedLifetime((a, b)) {
        r.record("sameHash", a.hash == b.hash)
        r.record("equal", a.isEqual(b))
    }
}
