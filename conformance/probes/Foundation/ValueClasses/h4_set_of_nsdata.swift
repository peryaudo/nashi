// SPDX-License-Identifier: Apache-2.0
// H4: a Set<NSData> of three objects, two of equal bytes: count.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_h4_set_of_nsdata(_ r: Recorder) {
    let s: Set<NSData> = [nsd([1, 2]), nsd([1, 2]), nsd([3])]
    r.record("count", s.count)
}
