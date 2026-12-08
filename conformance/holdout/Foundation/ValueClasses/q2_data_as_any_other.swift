// SPDX-License-Identifier: Apache-2.0
// Q2: isEqual(_:) of nsd([0, 255]) against a Data of the same bytes passed as Any.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_q2_data_as_any_other(_ r: Recorder) {
    let d = nsd([0, 255])
    let other: Any? = Data([0, 255])
    r.record("equal", d.isEqual(other))
}
