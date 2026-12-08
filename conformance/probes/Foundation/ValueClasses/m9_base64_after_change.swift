// SPDX-License-Identifier: Apache-2.0
// M9: base64EncodedString() on a mutable receiver after an append and a write.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_m9_base64_after_change(_ r: Recorder) {
    let m = nsm([1, 2, 3])
    m.append([4, 5] as [UInt8], length: 2)
    m.mutableBytes.storeBytes(of: 9, toByteOffset: 0, as: UInt8.self)

      r.record("base64", m.base64EncodedString())
}
