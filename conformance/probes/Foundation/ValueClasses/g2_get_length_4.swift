// SPDX-License-Identifier: Apache-2.0
// G2: getBytes(_:length: 4) from the bytes [1, 2, 3, 4] into 8 bytes preset to 0xAA: the buffer.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_g2_get_length_4(_ r: Recorder) {
    let d = nsd([1, 2, 3, 4])
    var buf = [UInt8](repeating: 0xAA, count: 8)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: 4) }
    r.record("buffer", buf.map { Int($0) })
}
