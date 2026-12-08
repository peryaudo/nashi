// SPDX-License-Identifier: Apache-2.0
// E5: repeated next() of makeIterator() on 3, 2, 1 as numbers.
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

func probe_Foundation_NSOrderedSet_e5_make_iterator_other(_ r: Recorder) {
    var it = onum([3, 2, 1]).makeIterator()
    var got: [String] = []
    while let x = it.next() { got.append(txt(x)) }
    r.record("members", got)
}
