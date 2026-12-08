// SPDX-License-Identifier: Apache-2.0
// M8: the last byte written through mutableBytes, read back with getBytes and subdata(with:).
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

/// The bytes of a Data value as integers.
private func ints(_ d: Data) -> [Int] { d.map { Int($0) } }

func probe_Foundation_ValueClasses_m8_mutable_bytes_write_other(_ r: Recorder) {
    let m = nsm([6, 6, 6, 6])
    m.mutableBytes.storeBytes(of: 0, toByteOffset: 3, as: UInt8.self)
    r.record("bytes", bytes(m))
    r.record("subdata", ints(m.subdata(with: NSRange(location: 2, length: 2))))
}
