// SPDX-License-Identifier: Apache-2.0
// B1: a Data of 64 bytes bridged to NSData with as: length and bytes.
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

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_b1_data_to_nsdata_64_other(_ r: Recorder) {
    let o = Data(seq(64)) as NSData
    r.record("length", o.length)
    r.record("bytes", bytes(o))
}
