// SPDX-License-Identifier: Apache-2.0
// B4: (m as Data) as NSData === m for an NSMutableData.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_b4_round_trip_identity_mutable(_ r: Recorder) {
    let m = nsm(seq(20))
    let back = (m as Data) as NSData
    r.record("identical", back === m)
}
