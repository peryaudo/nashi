// SPDX-License-Identifier: Apache-2.0
// M13: replaceObjects(in: (3, 2), with: x, count 1) on a, b, c, d (may end the process).
import Foundation
import ProbeKit

/// The text of a member: a string as it is, a number as its integer.
private func txt(_ x: Any) -> String {
    if let s = x as? String { return s }
    if let n = x as? NSNumber { return "\(n.intValue)" }
    return "?"
}

/// The members of an ordered set read by index, as text.
private func mem(_ s: NSOrderedSet) -> [String] { (0..<s.count).map { txt(s.object(at: $0)) } }

/// A mutable ordered set of strings filled with add(_:).
private func mset(_ a: [String]) -> NSMutableOrderedSet {
    let m = NSMutableOrderedSet()
    for x in a { m.add(x) }
    return m
}

private func rng(_ l: Int, _ n: Int) -> NSRange { NSRange(location: l, length: n) }

/// Calls body with a C array of the given objects.
private func withC<T>(_ a: [AnyObject], _ body: (UnsafePointer<AnyObject>?) -> T) -> T {
    a.withUnsafeBufferPointer { body($0.baseAddress) }
}

func probe_Foundation_NSOrderedSet_m13_replace_in_past_end(_ r: Recorder) {
    let m = mset(["a", "b", "c", "d"])
    let objs: [AnyObject] = ["x"].map { NSString(string: $0) }
    withC(objs) { m.replaceObjects(in: rng(3, 2), with: $0, count: 1) }
    r.record("members", mem(m))
    r.record("count", m.count)
}
