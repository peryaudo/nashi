// SPDX-License-Identifier: Apache-2.0
// Q1: isEqual(to:) of [4] against [4, 4].
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_q1_prefix_other(_ r: Recorder) {
    let d = nsd([4])
    r.record("equal", d.isEqual(to: Data([4, 4])))
}
