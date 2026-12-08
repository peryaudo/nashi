// SPDX-License-Identifier: Apache-2.0
// H4: hashValue == hash for an NSData.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_h4_hash_value_nsdata(_ r: Recorder) {
    let d = nsd([1, 2, 3])
    r.record("equal", d.hashValue == d.hash)
}
