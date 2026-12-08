// SPDX-License-Identifier: Apache-2.0
// Q5: mutableCopy() of an NSMutableData, the original then appended to: kind, identity, equality, the copy's bytes.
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

func probe_Foundation_ValueClasses_q5_mutable_copy_of_mutable(_ r: Recorder) {
    let m = nsm([1, 2, 3])
    let c = m.mutableCopy() as AnyObject
    r.record("is_mutable", c is NSMutableData)
    r.record("identical", c === m)
    r.record("equal", m.isEqual(c))
    m.append([4] as [UInt8], length: 1)
    r.record("original", bytes(m))
    r.record("copy", (c as? NSData).map { bytes($0) })
}
