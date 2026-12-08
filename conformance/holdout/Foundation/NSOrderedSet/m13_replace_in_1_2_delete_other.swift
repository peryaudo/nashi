// SPDX-License-Identifier: Apache-2.0
// M13: replaceObjects(in: (0, 2), count 0) on p, q, r.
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

func probe_Foundation_NSOrderedSet_m13_replace_in_1_2_delete_other(_ r: Recorder) {
    let m = mset(["p", "q", "r"])
    let objs: [AnyObject] = [NSString(string: "x")]
    withC(objs) { m.replaceObjects(in: rng(0, 2), with: $0, count: 0) }
    r.record("members", mem(m))
}
