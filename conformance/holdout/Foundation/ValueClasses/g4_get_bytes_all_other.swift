// SPDX-License-Identifier: Apache-2.0
// G4: the deprecated getBytes(_:) of 6 bytes into a buffer of exactly 6.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_g4_get_bytes_all_other(_ r: Recorder) {
    let d = nsd([0, 255, 1, 254, 2, 253])
    var buf = [UInt8](repeating: 0x11, count: 6)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!) }
    r.record("buffer", buf.map { Int($0) })
}
