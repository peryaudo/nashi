// SPDX-License-Identifier: Apache-2.0
// Q5: mutableCopy() of an empty NSData, the copy then given a byte: kind and the original's length.
import Foundation
import ProbeKit

/// The bytes of a data object as integers, read with getBytes(_:length:) into a buffer of the probe.
private func bytes(_ d: NSData) -> [Int] {
    let n = d.length
    if n == 0 { return [] }
    var buf = [UInt8](repeating: 0, count: n)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: n) }
    return buf.map { Int($0) }
}

func probe_Foundation_ValueClasses_q5_mutable_copy_of_nsdata_other(_ r: Recorder) {
    let d = NSData()
    let c = d.mutableCopy() as AnyObject
    r.record("is_mutable", c is NSMutableData)
    (c as? NSMutableData)?.append([4] as [UInt8], length: 1)
    r.record("original_length", d.length)
    r.record("copy", (c as? NSData).map { bytes($0) })
}
