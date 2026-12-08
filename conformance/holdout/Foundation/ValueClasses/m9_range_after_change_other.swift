// SPDX-License-Identifier: Apache-2.0
// M9: range(of:options:in:) on a mutable receiver after its length was set to 7.
import Foundation
import ProbeKit

/// An NSMutableData made with init(bytes:length:) from the given bytes; NSMutableData() for none.
private func nsm(_ b: [UInt8]) -> NSMutableData {
    if b.isEmpty { return NSMutableData() }
    return b.withUnsafeBytes { NSMutableData(bytes: $0.baseAddress, length: $0.count) }
}

/// Records a range answered by a search: whether it is a miss, and otherwise location and length.
private func recordRange(_ r: Recorder, _ x: NSRange) {
    let miss = x.location == NSNotFound
    r.record("not_found", miss)
    r.record("location", miss ? nil : x.location)
    r.record("length", miss ? nil : x.length)
}

func probe_Foundation_ValueClasses_m9_range_after_change_other(_ r: Recorder) {
    let m = nsm([1, 2, 3])
    m.length = 7
    recordRange(r, m.range(of: Data([0, 0]), options: .backwards, in: NSRange(location: 0, length: m.length)))
}
