// SPDX-License-Identifier: Apache-2.0
// M2: add(_:count:) on a, b with c, a, d and count 3.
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

/// Calls body with a C array of the given objects.
private func withC<T>(_ a: [AnyObject], _ body: (UnsafePointer<AnyObject>?) -> T) -> T {
    a.withUnsafeBufferPointer { body($0.baseAddress) }
}

func probe_Foundation_NSOrderedSet_m2_add_count(_ r: Recorder) {
    let m = mset(["a", "b"])
    let objs: [AnyObject] = ["c", "a", "d"].map { NSString(string: $0) }
    withC(objs) { m.add($0, count: 3) }
    r.record("members", mem(m))
}
