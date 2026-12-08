// SPDX-License-Identifier: Apache-2.0
// H2: hash of two objects sharing the first 200 bytes, of lengths 200 and 201: equal or not.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// n bytes, the byte at index i being i modulo 256.
private func mod256(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0) } }

func probe_Foundation_ValueClasses_h2_differ_in_length(_ r: Recorder) {
    let a = nsd(mod256(200))
    let b = nsd(mod256(201))
    r.record("equal_hash", a.hash == b.hash)
}
