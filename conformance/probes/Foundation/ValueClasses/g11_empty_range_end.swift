// SPDX-License-Identifier: Apache-2.0
// G11: range(of: [1], options: [], in: NSRange(location: 8, length: 0)) in [1, 2, 3, 1, 2, 3, 1, 2]. May end the process; alone.
import Foundation
import ProbeKit

/// An NSData made with init(bytes:length:) from the given bytes; NSData() for none.
private func nsd(_ b: [UInt8]) -> NSData {
    if b.isEmpty { return NSData() }
    return b.withUnsafeBytes { NSData(bytes: $0.baseAddress, length: $0.count) }
}

/// Records a range answered by a search: whether it is a miss, and otherwise location and length.
private func recordRange(_ r: Recorder, _ x: NSRange) {
    let miss = x.location == NSNotFound
    r.record("not_found", miss)
    r.record("location", miss ? nil : x.location)
    r.record("length", miss ? nil : x.length)
}

func probe_Foundation_ValueClasses_g11_empty_range_end(_ r: Recorder) {
    let d = nsd([1, 2, 3, 1, 2, 3, 1, 2])
    let x = d.range(of: Data([1]), options: [], in: NSRange(location: 8, length: 0))
    recordRange(r, x)
}
