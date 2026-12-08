// SPDX-License-Identifier: Apache-2.0
// C8: NSMutableData(capacity: 16) given 20 bytes by append: length and bytes.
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

func probe_Foundation_ValueClasses_c8_capacity_16_append_20(_ r: Recorder) {
    guard let m = NSMutableData(capacity: 16) else {
        r.record("non_nil", false)
        return
    }
    let src = seq(20)
    src.withUnsafeBytes { m.append($0.baseAddress!, length: 20) }
    r.record("length", m.length)
    r.record("bytes", bytes(m))
}
