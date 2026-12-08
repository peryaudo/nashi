// SPDX-License-Identifier: Apache-2.0
// G13: the subscript of an NSData of 5 bytes at 0 and at the last index.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_g13_subscript_5(_ r: Recorder) {
    let o = nsd(seq(5))
    r.record("at_0", Int(o[0]))
    r.record("at_last", Int(o[o.endIndex - 1]))
}
