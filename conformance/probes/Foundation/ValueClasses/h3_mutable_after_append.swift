// SPDX-License-Identifier: Apache-2.0
// H3: hash of an NSMutableData before and after a byte is appended: changed or not.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

func probe_Foundation_ValueClasses_h3_mutable_after_append(_ r: Recorder) {
    let m = nsm([1, 2, 3])
    let before = m.hash
    m.append([4] as [UInt8], length: 1)
    r.record("changed", before != m.hash)
}
