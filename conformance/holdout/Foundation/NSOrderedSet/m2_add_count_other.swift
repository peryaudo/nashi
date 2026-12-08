// SPDX-License-Identifier: Apache-2.0
// M2: add(_:count:) on x with y, x, z, w and count 4.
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

func probe_Foundation_NSOrderedSet_m2_add_count_other(_ r: Recorder) {
    let m = mset(["x"])
    let objs: [AnyObject] = ["y", "x", "z", "w"].map { NSString(string: $0) }
    withC(objs) { m.add($0, count: 4) }
    r.record("members", mem(m))
}
