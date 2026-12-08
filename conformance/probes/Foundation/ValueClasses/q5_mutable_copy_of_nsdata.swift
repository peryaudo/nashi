// SPDX-License-Identifier: Apache-2.0
// Q5: mutableCopy() of an NSData, the copy then appended to: kind, identity, equality, the original's bytes.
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

func probe_Foundation_ValueClasses_q5_mutable_copy_of_nsdata(_ r: Recorder) {
    let d = nsd([1, 2, 3])
    let c = d.mutableCopy() as AnyObject
    r.record("is_mutable", c is NSMutableData)
    r.record("identical", c === d)
    r.record("equal", d.isEqual(c))
    (c as? NSMutableData)?.append([4] as [UInt8], length: 1)
    r.record("original", bytes(d))
    r.record("copy", (c as? NSData).map { bytes($0) })
}
