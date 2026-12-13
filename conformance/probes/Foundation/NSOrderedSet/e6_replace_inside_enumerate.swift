// SPDX-License-Identifier: Apache-2.0
// E6: replaceObject(at:with:) of the next member inside enumerateObjects(_:) on a, b, c.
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

func probe_Foundation_NSOrderedSet_e6_replace_inside_enumerate(_ r: Recorder) {
    let m = mset(["a", "b", "c"])
    var seen: [String] = []
    m.enumerateObjects { x, i, _ in
        seen.append("\(i)\(txt(x))")
        if seen.count == 1 { m.replaceObject(at: 1, with: "z") }
    }
    r.record("seen", seen)
}
