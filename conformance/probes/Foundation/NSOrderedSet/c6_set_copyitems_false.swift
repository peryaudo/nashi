// SPDX-License-Identifier: Apache-2.0
// C6: init(set:copyItems:) false with two items: copy calls and count.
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

func probe_Foundation_NSOrderedSet_c6_set_copyitems_false(_ r: Recorder) {
    let a = Item(1), b = Item(2)
    let s = NSOrderedSet(set: Set<AnyHashable>([a, b]), copyItems: false)
    r.record("count", s.count)
    r.record("copies", [a.copies, b.copies])
}
