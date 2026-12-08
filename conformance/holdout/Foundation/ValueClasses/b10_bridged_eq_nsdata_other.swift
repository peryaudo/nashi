// SPDX-License-Identifier: Apache-2.0
// B10: (d as NSData) == ns for different bytes.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_b10_bridged_eq_nsdata_other(_ r: Recorder) {
    let ns = nsd([1, 2, 3])
    r.record("eq", (Data([1, 2]) as NSData) == ns)
}
