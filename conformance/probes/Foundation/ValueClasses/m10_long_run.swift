// SPDX-License-Identifier: Apache-2.0
// M10: 1000 appends of one byte to NSMutableData(capacity: 4): length and the sum of the bytes.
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

func probe_Foundation_ValueClasses_m10_long_run(_ r: Recorder) {
    guard let m = NSMutableData(capacity: 4) else {
        r.record("non_nil", false)
        return
    }
    for i in 0..<1000 {
        var b = UInt8(truncatingIfNeeded: i)
        m.append(&b, length: 1)
    }
    r.record("length", m.length)
    r.record("sum", bytes(m).reduce(0, +))
}
