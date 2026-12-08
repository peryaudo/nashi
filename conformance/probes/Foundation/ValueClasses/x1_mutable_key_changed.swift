// SPDX-License-Identifier: Apache-2.0
// X1: an NSMutableData used as a key and changed afterwards: found by an NSData of the old bytes, of the new bytes.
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

func probe_Foundation_ValueClasses_x1_mutable_key_changed(_ r: Recorder) {
    let dict = NSMutableDictionary()
    let key = nsm([1, 2])
    dict[key] = "a"
    key.append([3] as [UInt8], length: 1)
    r.record("by_old", dict[nsd([1, 2])] as? String)
    r.record("by_new", dict[nsd([1, 2, 3])] as? String)
}
