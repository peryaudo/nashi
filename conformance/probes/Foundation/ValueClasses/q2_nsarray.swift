// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) of nsd([1, 2, 3]) against an NSArray of the byte values.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_q2_nsarray(_ r: Recorder) {
    let d = nsd([1, 2, 3])
    let other: Any? = NSArray(array: [1, 2, 3])
    r.record("equal", d.isEqual(other))
}
