// SPDX-License-Identifier: Apache-2.0
// M5: replaceBytes(in: (0, 1), withBytes: [5, 5, 5], length: 3).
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

func probe_Foundation_ValueClasses_m5_grow_other(_ r: Recorder) {
    let m = nsm([1, 2])
    let new: [UInt8] = [5, 5, 5]
    new.withUnsafeBytes { m.replaceBytes(in: NSRange(location: 0, length: 1), withBytes: $0.baseAddress, length: 3) }
    r.record("length", m.length)
    r.record("bytes", bytes(m))
}
