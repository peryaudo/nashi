// SPDX-License-Identifier: Apache-2.0
// M4: replaceBytes(in: (5, 2), withBytes:) with [6, 7]. The location is the length. May end the process; alone.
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

func probe_Foundation_ValueClasses_m4_replace_at_length(_ r: Recorder) {
    let m = nsm([1, 2, 3, 4, 5])
    let new: [UInt8] = [6, 7]
    new.withUnsafeBytes { m.replaceBytes(in: NSRange(location: 5, length: 2), withBytes: $0.baseAddress!) }
    r.record("length", m.length)
    r.record("bytes", bytes(m))
}
