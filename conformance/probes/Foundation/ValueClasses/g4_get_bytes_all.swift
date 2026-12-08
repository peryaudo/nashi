// SPDX-License-Identifier: Apache-2.0
// G4: the deprecated getBytes(_:) into a buffer of exactly length bytes.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_g4_get_bytes_all(_ r: Recorder) {
    let d = nsd([5, 6, 7])
    var buf = [UInt8](repeating: 0, count: 3)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!) }
    r.record("buffer", buf.map { Int($0) })
}
