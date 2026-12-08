// SPDX-License-Identifier: Apache-2.0
// C9: NSMutableData(length: 33): non-nil, length, the sum of the bytes.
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

func probe_Foundation_ValueClasses_c9_length_33_other(_ r: Recorder) {
    let m = NSMutableData(length: 33)
    r.record("non_nil", m != nil)
    r.record("length", m?.length)
    r.record("sum", m.map { bytes($0).reduce(0, +) })
}
