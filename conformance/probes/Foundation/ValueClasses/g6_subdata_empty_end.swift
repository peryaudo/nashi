// SPDX-License-Identifier: Apache-2.0
// G6: subdata(with: (5, 0)) of seq(5): the bytes. May end the process; alone.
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

func probe_Foundation_ValueClasses_g6_subdata_empty_end(_ r: Recorder) {
    let d = nsd(seq(5))
    let s = d.subdata(with: NSRange(location: 5, length: 0))
    r.record("count", s.count)
    r.record("bytes", ints(s))
}
