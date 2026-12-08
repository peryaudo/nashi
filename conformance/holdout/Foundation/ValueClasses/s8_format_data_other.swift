// SPDX-License-Identifier: Apache-2.0
// S8: String(format: "%@") of an NSMutableData of 2 bytes against its description.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_s8_format_data_other(_ r: Recorder) {
    let d = nsm([254, 1])
    let s = String(format: "%@", d)
    r.record("equal", s == d.description)
}
