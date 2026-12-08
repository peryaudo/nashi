// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) of nsd([0x61, 0x62, 0x63]) against an NSString of the same UTF-8 bytes.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_q2_nsstring(_ r: Recorder) {
    let d = nsd([0x61, 0x62, 0x63])
    let other: Any? = NSString(string: "abc")
    r.record("equal", d.isEqual(other))
}
