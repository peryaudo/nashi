// SPDX-License-Identifier: Apache-2.0
// G6: subdata(with: (4, 4)) of seq(9): the bytes.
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

func probe_Foundation_ValueClasses_g6_subdata_inside_other(_ r: Recorder) {
    let d = nsd(seq(9))
    let s = d.subdata(with: NSRange(location: 4, length: 4))
    r.record("count", s.count)
    r.record("bytes", ints(s))
}
