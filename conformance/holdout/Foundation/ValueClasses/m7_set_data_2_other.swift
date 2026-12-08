// SPDX-License-Identifier: Apache-2.0
// M7: setData(_:) with a Data of 7 bytes onto 1 byte.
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

func probe_Foundation_ValueClasses_m7_set_data_2_other(_ r: Recorder) {
    let m = nsm([0])
    m.setData(Data([1, 1, 2, 3, 5, 8, 13]))
    r.record("length", m.length)
    r.record("bytes", bytes(m))
}
