// SPDX-License-Identifier: Apache-2.0
// F10: classForKeyedArchiver of an NSMutableArray subclass of three whose classForCoder answers itself.
import Foundation
import ProbeKit

/// Whether a class is the one given, compared by identity.
private func same(_ c: AnyClass, _ d: AnyClass) -> Bool { ObjectIdentifier(c) == ObjectIdentifier(d) }

/// An NSMutableArray subclass with the primitive methods over its own list.
@objc(NashiF10SelfMutableArrayOther)
final class F10SelfMutableArrayOther: NSMutableArray {
    private var items: [Any] = ["x", "y", "z"]
    override var count: Int { items.count }
    override func object(at index: Int) -> Any { items[index] }
    override func insert(_ anObject: Any, at index: Int) { items.insert(anObject, at: index) }
    override func removeObject(at index: Int) { items.remove(at: index) }
    override func add(_ anObject: Any) { items.append(anObject) }
    override func removeLastObject() { items.removeLast() }
    override func replaceObject(at index: Int, with anObject: Any) { items[index] = anObject }
    override var classForCoder: AnyClass { F10SelfMutableArrayOther.self }
}

func probe_Foundation_NSArray_f10_keyed_class_mutable_array_subclass_self_other(_ r: Recorder) {
    let a: NSArray = F10SelfMutableArrayOther()
    let c: AnyClass? = a.classForKeyedArchiver
    r.record("is_nil", c == nil)
    guard let c else { return }
    r.record("is_nsarray", same(c, NSArray.self))
    r.record("is_nsmutablearray", same(c, NSMutableArray.self))
    r.record("is_own_class", same(c, F10SelfMutableArrayOther.self))
}
