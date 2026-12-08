// SPDX-License-Identifier: Apache-2.0
// S8: indexes(ofObjectsAt:) over [1, 3] on four members: the last index.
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

func probe_Foundation_NSOrderedSet_s8_indexes_at_last(_ r: Recorder) {
    let s = oset(["a", "b", "c", "d"])
    var seen: [Int] = []
    _ = s.indexes(ofObjectsAt: idx([1, 3]), options: [], passingTest: { _, k, _ in
        seen.append(k)
        return false
    })
    r.record("seen", seen)
}
