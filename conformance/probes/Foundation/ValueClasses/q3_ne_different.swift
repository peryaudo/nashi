// SPDX-License-Identifier: Apache-2.0
// Q3: != between two NSData of different bytes.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_q3_ne_different(_ r: Recorder) {
    let a = nsd([1, 2, 3])
    let b = nsd([1, 2, 4])
    r.record("ne", a != b)
}
