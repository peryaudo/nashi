// SPDX-License-Identifier: Apache-2.0
// C10: NSMutableData(bytes:length:): is NSMutableData, and append extends it.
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

func probe_Foundation_ValueClasses_c10_inherited_bytes_length(_ r: Recorder) {
    let src: [UInt8] = [1, 2, 3]
    let m = src.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: 3) }
    let o: Any = m
    r.record("is_mutable", o is NSMutableData)
    m.append([4] as [UInt8], length: 1)
    r.record("bytes", bytes(m))
}
