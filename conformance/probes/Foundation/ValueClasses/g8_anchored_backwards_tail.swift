// SPDX-License-Identifier: Apache-2.0
// G8: range(of: [3, 1, 2], options: [.anchored, .backwards], in: NSRange(location: 0, length: 8)) in [1, 2, 3, 1, 2, 3, 1, 2].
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

func probe_Foundation_ValueClasses_g8_anchored_backwards_tail(_ r: Recorder) {
    let d = nsd([1, 2, 3, 1, 2, 3, 1, 2])
    let x = d.range(of: Data([3, 1, 2]), options: [.anchored, .backwards], in: NSRange(location: 0, length: 8))
    recordRange(r, x)
}
