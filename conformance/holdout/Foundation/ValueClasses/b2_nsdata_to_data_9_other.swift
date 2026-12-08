// SPDX-License-Identifier: Apache-2.0
// B2: an NSData of 9 bytes bridged to Data with as: count and bytes.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes of a Data value as integers.
private func ints(_ d: Data) -> [Int] { d.map { Int($0) } }

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_b2_nsdata_to_data_9_other(_ r: Recorder) {
    let v = nsd(seq(9)) as Data
    r.record("count", v.count)
    r.record("bytes", ints(v))
}
