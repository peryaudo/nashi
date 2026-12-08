// SPDX-License-Identifier: Apache-2.0
// X1: two distinct NSData of equal bytes set as keys in an NSMutableDictionary: count.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_x1_key_equal_bytes(_ r: Recorder) {
    let dict = NSMutableDictionary()
    dict[nsd([1, 2])] = "a"
    dict[nsd([1, 2])] = "b"
    r.record("count", dict.count)
    r.record("value", dict[nsd([1, 2])] as? String)
}
