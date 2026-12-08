// SPDX-License-Identifier: Apache-2.0
// G3: getBytes(_:range: (3, 3)) from the bytes [10, 20, 30, 40, 50, 60, 70] into 8 bytes preset to 0xAA: the buffer.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_g3_range_inside_other(_ r: Recorder) {
    let d = nsd([10, 20, 30, 40, 50, 60, 70])
    var buf = [UInt8](repeating: 0xAA, count: 8)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, range: NSRange(location: 3, length: 3)) }
    r.record("buffer", buf.map { Int($0) })
}
