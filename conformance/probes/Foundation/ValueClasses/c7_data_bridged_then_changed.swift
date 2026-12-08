// SPDX-License-Identifier: Apache-2.0
// C7: init(data:) with a Data bridged by as from an NSMutableData that is changed afterwards: the bytes.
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

/// The bytes 1 to n (modulo 256).
private func seq(_ n: Int) -> [UInt8] { (0..<n).map { UInt8(truncatingIfNeeded: $0 + 1) } }

func probe_Foundation_ValueClasses_c7_data_bridged_then_changed(_ r: Recorder) {
    let m = nsm(seq(4))
    let d = NSData(data: m as Data)
    m.append([9] as [UInt8], length: 1)
    m.mutableBytes.storeBytes(of: 0x77, toByteOffset: 0, as: UInt8.self)
    r.record("bytes", bytes(d))
    r.record("source", bytes(m))
}
