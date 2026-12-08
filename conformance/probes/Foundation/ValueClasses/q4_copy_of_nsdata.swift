// SPDX-License-Identifier: Apache-2.0
// Q4: copy() of an NSData made from bytes: identical to the receiver, equal.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_q4_copy_of_nsdata(_ r: Recorder) {
    let d = nsd([1, 2, 3])
    let c = d.copy() as AnyObject
    r.record("identical", c === d)
    r.record("equal", d.isEqual(c))
}
