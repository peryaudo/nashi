// SPDX-License-Identifier: Apache-2.0
// K10: a subclass of NSOrderedSet overriding count, object(at:) and index(of:) answers the derived members.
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

func probe_Foundation_NSOrderedSet_k10_subclass_primitives(_ r: Recorder) {
    final class Three: NSOrderedSet {
        let items = ["p", "q", "r"]
        override var count: Int { 3 }
        override func object(at i: Int) -> Any { items[i] }
        override func index(of o: Any) -> Int {
            if let s = o as? String, let i = items.firstIndex(of: s) { return i }
            return NSNotFound
        }
    }
    let s = Three()
    r.record("count", s.count)
    r.record("first", txt(s.firstObject as Any))
    r.record("last", txt(s.lastObject as Any))
    r.record("contains_q", s.contains("q"))
    r.record("contains_z", s.contains("z"))
    r.record("index_r", s.index(of: "r"))
    r.record("array", (s.array as [Any]).map { txt($0) })
}
