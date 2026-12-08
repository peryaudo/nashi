// SPDX-License-Identifier: Apache-2.0
// C10: NSMutableData(data:) of the empty Data: is NSMutableData, and append extends it.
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

func probe_Foundation_ValueClasses_c10_inherited_data_other(_ r: Recorder) {
    let m = NSMutableData(data: Data())
    let o: Any = m
    r.record("is_mutable", o is NSMutableData)
    m.append([7, 8] as [UInt8], length: 2)
    r.record("bytes", bytes(m))
}
