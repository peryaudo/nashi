// SPDX-License-Identifier: Apache-2.0
// G3: getBytes(_:range: (5, 0)) from the bytes [1, 2, 3, 4, 5] into 8 bytes preset to 0xAA: the buffer. May end the process; alone.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_g3_range_empty_end(_ r: Recorder) {
    let d = nsd([1, 2, 3, 4, 5])
    var buf = [UInt8](repeating: 0xAA, count: 8)
    buf.withUnsafeMutableBytes { d.getBytes($0.baseAddress!, range: NSRange(location: 5, length: 0)) }
    r.record("buffer", buf.map { Int($0) })
}
