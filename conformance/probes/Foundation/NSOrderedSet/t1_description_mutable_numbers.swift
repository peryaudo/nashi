// SPDX-License-Identifier: Apache-2.0
// T1: description of an NSMutableOrderedSet (numbers).
import Foundation
import ProbeKit

private func num(_ x: Any) -> Int { (x as? NSNumber)?.intValue ?? -1 }

/// A mutable ordered set of numbers filled with add(_:).
private func mnum(_ a: [Int]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(NSNumber(value: x)) }
    return m
}

func probe_Foundation_NSOrderedSet_t1_description_mutable_numbers(_ r: Recorder) {
    let s = mnum([1, 2])
    let d = s.description
    r.record("text", d)
    r.record("utf16", d.utf16.map { Int($0) })
}
