// SPDX-License-Identifier: Apache-2.0
// G10: range(of: [7, 7], options: .backwards, in: NSRange(location: 0, length: 4)) in [7, 7, 7, 7].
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

func probe_Foundation_ValueClasses_g10_overlap_backwards_other(_ r: Recorder) {
    let d = nsd([7, 7, 7, 7])
    let x = d.range(of: Data([7, 7]), options: .backwards, in: NSRange(location: 0, length: 4))
    recordRange(r, x)
}
