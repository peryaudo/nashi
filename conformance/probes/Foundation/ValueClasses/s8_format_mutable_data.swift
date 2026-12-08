// SPDX-License-Identifier: Apache-2.0
// S8: String(format: "%@") of an NSMutableData of 4 bytes against its description.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_s8_format_mutable_data(_ r: Recorder) {
    let d = NSMutableData()
    d.append([1, 2, 3, 4] as [UInt8], length: 4)
    let s = String(format: "%@", d)
    r.record("equal", s == d.description)
    r.record("text", s)
}
