// SPDX-License-Identifier: Apache-2.0
// B3: an NSMutableData bridged to Data, then appended to and overwritten through mutableBytes: the value's bytes.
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

func probe_Foundation_ValueClasses_b3_mutable_to_data_then_changed(_ r: Recorder) {
    let m = nsm(seq(5))
    let v = m as Data
    m.append([9] as [UInt8], length: 1)
    m.mutableBytes.storeBytes(of: 0x77, toByteOffset: 0, as: UInt8.self)
    r.record("bytes", ints(v))
}
