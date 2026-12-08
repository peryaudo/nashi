// SPDX-License-Identifier: Apache-2.0
// Normal: isEqual(_:) and hash of two NSData objects made apart with the same 1000 bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_nsdata_is_equal_same_bytes_large(_ r: Recorder) {
    let bytes = (0..<1000).map { UInt8($0 % 251) }
    let a = NSData(bytes: bytes, length: 1000)
    let b = NSData(bytes: bytes, length: 1000)
    withExtendedLifetime((a, b)) {
        r.record("isEqual", a.isEqual(b))
        r.record("sameHash", a.hash == b.hash)
    }
}
