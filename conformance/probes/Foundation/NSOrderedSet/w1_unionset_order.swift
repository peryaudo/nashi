// SPDX-License-Identifier: Apache-2.0
// W1: the added members of unionSet follow iteration of the argument.
import Foundation
import ProbeKit

private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

private func mem(_ s: NSOrderedSet) -> [String] { (0..<s.count).map { txt(s.object(at: $0)) } }

private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

private func idx(_ a: [Int]) -> IndexSet { IndexSet(a) }

private func rng(_ l: Int, _ n: Int) -> NSRange { NSRange(location: l, length: n) }

private func withC<T>(_ a: [AnyObject], _ body: (UnsafePointer<AnyObject>?) -> T) -> T {
    a.withUnsafeBufferPointer { body($0.baseAddress) }
}

func probe_Foundation_NSOrderedSet_w1_unionset_order(_ r: Recorder) {
    let arg = Set<AnyHashable>(["c", "d", "e", "f", "g"] as [String])
    let m = mset(["a", "b"])
    m.unionSet(arg)
    r.record("count", m.count)
    r.record("suffix_matches", Array(mem(m).dropFirst(2)) == arg.map { txt($0.base) })
}
