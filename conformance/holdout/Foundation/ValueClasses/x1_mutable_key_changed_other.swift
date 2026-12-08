// SPDX-License-Identifier: Apache-2.0
// X1: an NSMutableData used as a key and then emptied: found by an NSData of the old bytes.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_x1_mutable_key_changed_other(_ r: Recorder) {
    let dict = NSMutableDictionary()
    let key = nsm([9])
    dict[key] = "z"
    key.length = 0
    r.record("by_old", dict[nsd([9])] as? String)
    r.record("count", dict.count)
}
