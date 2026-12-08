// SPDX-License-Identifier: Apache-2.0
// B3: an NSMutableData of 100 bytes bridged to Data, then its length set to 1: the value's count.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_b3_mutable_to_data_then_changed_other(_ r: Recorder) {
    let m = nsm(seq(100))
    let v = m as Data
    m.length = 1
    r.record("count", v.count)
}
