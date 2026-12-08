// SPDX-License-Identifier: Apache-2.0
// M8: a byte written through the mutableBytes of a mutableCopy(): the original's bytes.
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

func probe_Foundation_ValueClasses_m8_mutable_bytes_of_copy(_ r: Recorder) {
    let m = nsm([1, 2, 3])
    let c = m.mutableCopy() as! NSMutableData
    c.mutableBytes.storeBytes(of: 0x42, toByteOffset: 0, as: UInt8.self)
    r.record("original", bytes(m))
    r.record("copy", bytes(c))
}
