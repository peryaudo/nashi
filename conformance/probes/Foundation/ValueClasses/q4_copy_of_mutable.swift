// SPDX-License-Identifier: Apache-2.0
// Q4: copy() of an NSMutableData, the original then appended to: identity, the copy's bytes, whether it is mutable.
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

func probe_Foundation_ValueClasses_q4_copy_of_mutable(_ r: Recorder) {
    let m = nsm([1, 2, 3])
    let c = m.copy() as AnyObject
    r.record("identical", c === m)
    m.append([4] as [UInt8], length: 1)
    r.record("copy_bytes", (c as? NSData).map { bytes($0) })
    r.record("copy_is_mutable", c is NSMutableData)
}
