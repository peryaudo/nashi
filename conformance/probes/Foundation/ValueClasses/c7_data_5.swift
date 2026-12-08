// SPDX-License-Identifier: Apache-2.0
// C7: init(data:) with Data([1, 2, 3, 4, 5]): length and bytes.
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

func probe_Foundation_ValueClasses_c7_data_5(_ r: Recorder) {
    let d = NSData(data: Data([1, 2, 3, 4, 5]))
    r.record("length", d.length)
    r.record("bytes", bytes(d))
}
