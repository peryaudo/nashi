// SPDX-License-Identifier: Apache-2.0
// G2: getBytes(_:length: 8) from the 3 bytes [9, 8, 7] into 8 bytes preset to 0xAA: the head, and whether the rest is untouched.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_g2_get_length_8_other(_ r: Recorder) {
    let d = nsd([9, 8, 7])
    var buf = [UInt8](repeating: 0xAA, count: 8)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, length: 8) }
    r.record("head", buf[0..<3].map { Int($0) })
    r.record("rest_untouched", buf[3...].allSatisfy { $0 == 0xAA })
}
