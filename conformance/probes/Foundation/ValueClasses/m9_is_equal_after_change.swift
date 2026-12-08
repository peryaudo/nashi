// SPDX-License-Identifier: Apache-2.0
// M9: isEqual(to:) on a mutable receiver after an append and a write.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_m9_is_equal_after_change(_ r: Recorder) {
    let m = nsm([1, 2, 3])
    m.append([4, 5] as [UInt8], length: 2)
    m.mutableBytes.storeBytes(of: 9, toByteOffset: 0, as: UInt8.self)

      r.record("equal_new", m.isEqual(to: Data([9, 2, 3, 4, 5])))
      r.record("equal_old", m.isEqual(to: Data([1, 2, 3])))
}
