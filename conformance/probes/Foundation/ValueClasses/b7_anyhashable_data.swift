// SPDX-License-Identifier: Apache-2.0
// B7: AnyHashable of an NSData against AnyHashable of a Data of equal bytes; the base of the first.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_b7_anyhashable_data(_ r: Recorder) {
    let a = AnyHashable(nsd([1, 2, 3]))
    let b = AnyHashable(Data([1, 2, 3]))
    r.record("equal", a == b)
    r.record("base_is_data", a.base is Data)
    r.record("base_is_nsdata", (a.base as AnyObject) is NSData)
    r.record("set_count", Set([a, b]).count)
}
