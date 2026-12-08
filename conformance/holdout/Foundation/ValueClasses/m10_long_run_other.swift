// SPDX-License-Identifier: Apache-2.0
// M10: 700 appends of two bytes to NSMutableData(capacity: 1): length and the sum of the bytes.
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

func probe_Foundation_ValueClasses_m10_long_run_other(_ r: Recorder) {
    guard let m = NSMutableData(capacity: 1) else {
        r.record("non_nil", false)
        return
    }
    for i in 0..<700 {
        let b: [UInt8] = [UInt8(truncatingIfNeeded: i), 1]
        m.append(b, length: 2)
    }
    r.record("length", m.length)
    r.record("sum", bytes(m).reduce(0, +))
}
