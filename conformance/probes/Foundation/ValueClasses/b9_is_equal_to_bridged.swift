// SPDX-License-Identifier: Apache-2.0
// B9: isEqual(to:) with another NSData bridged with as Data.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_b9_is_equal_to_bridged(_ r: Recorder) {
    let a = nsd([1, 2, 3])
    let b = nsd([1, 2, 3])
    r.record("equal", a.isEqual(to: b as Data))
}
