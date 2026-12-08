// SPDX-License-Identifier: Apache-2.0
// Normal: whether the hash of two NSData objects made apart with the same 100 bytes is the same.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_hash_same_bytes(_ r: Recorder) {
    let bytes = (0..<100).map { UInt8($0) }
    let a = NSData(bytes: bytes, length: 100)
    let b = NSData(bytes: bytes, length: 100)
    withExtendedLifetime((a, b)) {
        r.record("identical", a === b)
        r.record("sameHash", a.hash == b.hash)
    }
}
