// SPDX-License-Identifier: Apache-2.0
// G9: range(of: [1, 2], options: .backwards, in: NSRange(location: 2, length: 5)) in [1, 2, 3, 1, 2, 3, 1, 2]. The occurrence at 6 lies past the range's end.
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

func probe_Foundation_ValueClasses_g9_subrange_backwards_straddle(_ r: Recorder) {
    let d = nsd([1, 2, 3, 1, 2, 3, 1, 2])
    let x = d.range(of: Data([1, 2]), options: .backwards, in: NSRange(location: 2, length: 5))
    recordRange(r, x)
}
