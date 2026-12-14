// SPDX-License-Identifier: Apache-2.0
// T9: debug text of an application NSMutableArray subclass.
import Foundation
import ProbeKit

/// The text with the digits of every "0x" address replaced by one fixed word.
private func noAddresses(_ s: String) -> String {
    let parts = s.components(separatedBy: "0x")
    let tails = parts.dropFirst().map { "ADDR" + String($0.drop(while: { $0.isHexDigit })) }
    return ([parts[0]] + tails).joined(separator: "0x")
}

/// Records the debug text of an array and whether String(reflecting:) gives the same.
private func record(_ r: Recorder, _ key: String, _ a: NSArray) {
    r.record(key, noAddresses(a.debugDescription))
    r.record(key + "_reflecting_same", String(reflecting: a) == a.debugDescription)
}

/// An NSMutableArray subclass with the primitive methods over its own list.
@objc(NashiT9MutableArrayOther)
private final class T9MutableArrayH: NSMutableArray {
    private var items: [Any] = []
    override var count: Int { items.count }
    override func object(at index: Int) -> Any { items[index] }
    override func insert(_ anObject: Any, at index: Int) { items.insert(anObject, at: index) }
    override func removeObject(at index: Int) { items.remove(at: index) }
    override func add(_ anObject: Any) { items.append(anObject) }
    override func removeLastObject() { items.removeLast() }
    override func replaceObject(at index: Int, with anObject: Any) { items[index] = anObject }
}

func probe_Foundation_NSArray_t9_text_mutable_subclass_other(_ r: Recorder) {
    let a = T9MutableArrayH()
    a.add("n")
    record(r, "subclass", a)
}
