// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of [1, 2, 3] against [9, 2, 3].
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_q1_differ_first(_ r: Recorder) {
    let d = nsd([1, 2, 3])
    r.record("equal", d.isEqual(to: Data([9, 2, 3])))
}
