// SPDX-License-Identifier: Apache-2.0
// T1: description of an NSOrderedSet (numbers).
import Foundation
import ProbeKit

private func num(_ x: Any) -> Int { (x as? NSNumber)?.intValue ?? -1 }

/// An ordered set of numbers made with init(array:).
private func onum(_ a: [Int]) -> NSOrderedSet { NSOrderedSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSOrderedSet_t1_description_immutable_numbers(_ r: Recorder) {
    let s = onum([1, 2])
    let d = s.description
    r.record("text", d)
    r.record("utf16", d.utf16.map { Int($0) })
}
