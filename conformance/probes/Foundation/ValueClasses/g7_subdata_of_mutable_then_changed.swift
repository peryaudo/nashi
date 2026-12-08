// SPDX-License-Identifier: Apache-2.0
// G7: subdata(with:) of an NSMutableData that is changed afterwards: the Data's bytes.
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

func probe_Foundation_ValueClasses_g7_subdata_of_mutable_then_changed(_ r: Recorder) {
    let m = nsm(seq(5))
    let s = m.subdata(with: NSRange(location: 0, length: 3))
    m.mutableBytes.storeBytes(of: 0x77, toByteOffset: 0, as: UInt8.self)
    m.append([9] as [UInt8], length: 1)
    r.record("bytes", ints(s))
}
