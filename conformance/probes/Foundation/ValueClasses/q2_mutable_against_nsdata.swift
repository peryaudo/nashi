// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) of nsm([1, 2, 3]) against an NSData of the same bytes.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_q2_mutable_against_nsdata(_ r: Recorder) {
    let d = nsm([1, 2, 3])
    let other: Any? = nsd([1, 2, 3])
    r.record("equal", d.isEqual(other))
}
