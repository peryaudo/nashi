// SPDX-License-Identifier: Apache-2.0
// C1: init(bytes:length:) of 7 bytes, the source array overwritten afterwards: the object's bytes.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes of a data object as integers, read with getBytes(_:length:) into a buffer of the probe.
private func bytes(_ d: NSData) -> [Int] {
    let n = d.length
    if n == 0 { return [] }
    var buf = [UInt8](repeating: 0, count: n)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: n) }
    return buf.map { Int($0) }
}

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_c1_copies_7_other(_ r: Recorder) {
    var src = seq(7)
    let d = nsd(src)
    for i in src.indices { src[i] = 0xEE }
    r.record("source_overwritten", src.allSatisfy { $0 == 0xEE })
    r.record("bytes", bytes(d))
}
