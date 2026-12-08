// SPDX-License-Identifier: Apache-2.0
// Q3: == between two distinct NSData constants of equal bytes; their identity.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_q3_eq_distinct_equal(_ r: Recorder) {
    let a = nsd([1, 2, 3])
    let b = nsd([1, 2, 3])
    r.record("identical", a === b)
    r.record("eq", a == b)
}
