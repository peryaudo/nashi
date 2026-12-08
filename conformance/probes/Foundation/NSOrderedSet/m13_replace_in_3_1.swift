// SPDX-License-Identifier: Apache-2.0
// M13: replaceObjects(in: (3, 1), with: x, count 1) on a, b, c, d: the last range that fits.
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
private func oset(_ a: [String]) -> NSOrderedSet { NSOrderedSet(array: a) }
private func idx(_ a: [Int]) -> IndexSet { IndexSet(a) }
private func rng(_ l: Int, _ n: Int) -> NSRange { NSRange(location: l, length: n) }
private func withC<T>(_ a: [AnyObject], _ body: (UnsafePointer<AnyObject>?) -> T) -> T {
    a.withUnsafeBufferPointer { body($0.baseAddress) }
}
private func strcmp(_ a: Any, _ b: Any) -> ComparisonResult {
    let x = txt(a), y = txt(b)
    return x < y ? .orderedAscending : (x == y ? .orderedSame : .orderedDescending)
}
private final class Item: NSObject, NSCopying {
    let v: Int
    var copies = 0
    init(_ v: Int) { self.v = v }
    override func isEqual(_ object: Any?) -> Bool { (object as? Item)?.v == v }
    override var hash: Int { v }
    func copy(with zone: NSZone? = nil) -> Any {
        copies += 1
        return Item(v)
    }
}

func probe_Foundation_NSOrderedSet_m13_replace_in_3_1(_ r: Recorder) {
    let m = mset(["a", "b", "c", "d"])
    let objs: [AnyObject] = ["x"].map { NSString(string: $0) }
    withC(objs) { m.replaceObjects(in: rng(3, 1), with: $0, count: 1) }
    r.record("members", mem(m))
}
