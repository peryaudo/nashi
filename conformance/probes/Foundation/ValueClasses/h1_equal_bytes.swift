// SPDX-License-Identifier: Apache-2.0
// H1: hash of two distinct NSData of equal bytes: equal.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_h1_equal_bytes(_ r: Recorder) {
    let a = nsd([1, 2, 3, 4])
    let b = nsd([1, 2, 3, 4])
    r.record("equal_hash", a.hash == b.hash)
}
