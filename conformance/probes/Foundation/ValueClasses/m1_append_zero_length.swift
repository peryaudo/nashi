// SPDX-License-Identifier: Apache-2.0
// M1: append(_:length: 0) with a valid pointer to the bytes 1 to 5.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes of a data object as integers, read with getBytes(_:length:) into a buffer of the probe.
private func bytes(_ d: NSData) -> [Int] {
    let n = d.length
    if n == 0 { return [] }
    var buf = [UInt8](repeating: 0, count: n)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: n) }
    return buf.map { Int($0) }
}

func probe_Foundation_ValueClasses_m1_append_zero_length(_ r: Recorder) {
    let m = nsm([1, 2, 3, 4, 5])
    m.append([6, 7, 8] as [UInt8], length: 0)
    r.record("length", m.length)
    r.record("bytes", bytes(m))
}
