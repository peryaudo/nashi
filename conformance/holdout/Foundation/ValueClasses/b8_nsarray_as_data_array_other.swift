// SPDX-License-Identifier: Apache-2.0
// B8: NSArray of two NSData as? [Data]: non-nil, with the bytes.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes of a Data value as integers.
private func ints(_ d: Data) -> [Int] { d.map { Int($0) } }

func probe_Foundation_ValueClasses_b8_nsarray_as_data_array_other(_ r: Recorder) {
    let a = NSArray(array: [nsd([1]), nsd([])])
    let v = a as? [Data]
    r.record("non_nil", v != nil)
    r.record("bytes", v.map { $0.map { ints($0) } })
}
