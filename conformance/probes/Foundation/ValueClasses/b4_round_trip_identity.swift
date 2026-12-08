// SPDX-License-Identifier: Apache-2.0
// B4: (ns as Data) as NSData === ns for an NSData made from bytes.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_b4_round_trip_identity(_ r: Recorder) {
    let ns = nsd(seq(20))
    let back = (ns as Data) as NSData
    r.record("identical", back === ns)
}
