// SPDX-License-Identifier: Apache-2.0
// M9: subdata(with:) on a mutable receiver after an append and a write.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

/// The bytes of a Data value as integers.
private func ints(_ d: Data) -> [Int] { d.map { Int($0) } }

func probe_Foundation_ValueClasses_m9_subdata_after_change(_ r: Recorder) {
    let m = nsm([1, 2, 3])
    m.append([4, 5] as [UInt8], length: 2)
    m.mutableBytes.storeBytes(of: 9, toByteOffset: 0, as: UInt8.self)

      r.record("subdata", ints(m.subdata(with: NSRange(location: 0, length: 5))))
}
