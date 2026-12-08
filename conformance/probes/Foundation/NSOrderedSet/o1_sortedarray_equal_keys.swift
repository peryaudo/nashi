// SPDX-License-Identifier: Apache-2.0
// O1: sortedArray(comparator:) with a comparator that treats every member as equal, on c, a, b.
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

func probe_Foundation_NSOrderedSet_o1_sortedarray_equal_keys(_ r: Recorder) {
    let s = oset(["c", "a", "b"])
    r.record("sorted", s.sortedArray(comparator: { _, _ in .orderedSame }).map { txt($0) })
}
