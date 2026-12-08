// SPDX-License-Identifier: Apache-2.0
// H4: a Set<NSData> of four objects, three of equal bytes: count.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_h4_set_of_nsdata_other(_ r: Recorder) {
    let s: Set<NSData> = [nsd([0]), nsd([0]), nsd([0]), nsd([0, 0])]
    r.record("count", s.count)
}
