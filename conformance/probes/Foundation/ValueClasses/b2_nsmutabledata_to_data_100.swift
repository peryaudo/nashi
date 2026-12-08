// SPDX-License-Identifier: Apache-2.0
// B2: an NSMutableData of 100 bytes bridged to Data with as: count and bytes.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes of a Data value as integers.
private func ints(_ d: Data) -> [Int] { d.map { Int($0) } }

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_b2_nsmutabledata_to_data_100(_ r: Recorder) {
    let v = nsm(seq(100)) as Data
    r.record("count", v.count)
    r.record("bytes", ints(v))
}
