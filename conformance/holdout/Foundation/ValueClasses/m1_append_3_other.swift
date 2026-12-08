// SPDX-License-Identifier: Apache-2.0
// M1: append(_:length:) of 2 of 4 bytes to the bytes 9, 9.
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

func probe_Foundation_ValueClasses_m1_append_3_other(_ r: Recorder) {
    let m = nsm([9, 9])
    m.append([1, 2, 3, 4] as [UInt8], length: 2)
    r.record("length", m.length)
    r.record("bytes", bytes(m))
}
