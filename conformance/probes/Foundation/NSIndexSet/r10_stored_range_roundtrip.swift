// SPDX-License-Identifier: Apache-2.0
// R10: the stored form of a negative-location insert, (61, 3) and (NSNotFound - 1, 1), archived and decoded.
import Foundation
import ProbeKit

private func ranges(_ s: NSIndexSet) -> [[Int]] {
    var o: [[Int]] = []
    s.enumerateRanges { rg, _ in o.append([rg.location, rg.length]) }
    return o
}

func probe_Foundation_NSIndexSet_r10_stored_range_roundtrip(_ r: Recorder) {
    let set = NSMutableIndexSet()
    set.add(in: NSRange(location: 61, length: 3))
    set.add(in: NSRange(location: NSNotFound - 1, length: 1))
    r.record("before_ranges", ranges(set))
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: set, requiringSecureCoding: true) else {
        r.record("archived", false)
        return
    }
    r.record("archived", true)
    let decoded = try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSMutableIndexSet.self, NSIndexSet.self] as [AnyClass], from: data)
    guard let ns = decoded as? NSIndexSet else {
        r.record("decoded", false)
        return
    }
    r.record("decoded", true)
    r.record("count", ns.count)
    r.record("ranges", ranges(ns))
}
