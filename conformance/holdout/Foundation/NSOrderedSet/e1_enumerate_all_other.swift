// SPDX-License-Identifier: Apache-2.0
// E1: enumerateObjects(_:) on 7, 8, 9, 10 as numbers.
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

private func num(_ x: Any) -> Int { (x as? NSNumber)?.intValue ?? -1 }

/// An ordered set of numbers made with init(array:).
private func onum(_ a: [Int]) -> NSOrderedSet { NSOrderedSet(array: a.map { NSNumber(value: $0) }) }

func probe_Foundation_NSOrderedSet_e1_enumerate_all_other(_ r: Recorder) {
    let s = onum([7, 8, 9, 10])
    var seen: [String] = []
    var at: [Int] = []
    s.enumerateObjects { x, k, _ in
        seen.append(txt(x))
        at.append(k)
    }
    r.record("members", seen)
    r.record("indexes", at)
}
