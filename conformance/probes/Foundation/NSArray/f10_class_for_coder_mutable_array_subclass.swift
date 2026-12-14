// SPDX-License-Identifier: Apache-2.0
// F10: classForCoder of an application NSMutableArray subclass that inherits it.
import Foundation
import ProbeKit

/// Whether a class is the one given, compared by identity.
private func same(_ c: AnyClass, _ d: AnyClass) -> Bool { ObjectIdentifier(c) == ObjectIdentifier(d) }

/// An NSMutableArray subclass with the primitive methods over its own list.
@objc(NashiF10CoderMutableArray)
final class F10CoderMutableArray: NSMutableArray {
    private var items: [Any] = ["a", "b"]
    override var count: Int { items.count }
    override func object(at index: Int) -> Any { items[index] }
    override func insert(_ anObject: Any, at index: Int) { items.insert(anObject, at: index) }
    override func removeObject(at index: Int) { items.remove(at: index) }
    override func add(_ anObject: Any) { items.append(anObject) }
    override func removeLastObject() { items.removeLast() }
    override func replaceObject(at index: Int, with anObject: Any) { items[index] = anObject }
}

func probe_Foundation_NSArray_f10_class_for_coder_mutable_array_subclass(_ r: Recorder) {
    let a: NSArray = F10CoderMutableArray()
    r.record("is_nsarray", same(a.classForCoder, NSArray.self))
    r.record("is_nsmutablearray", same(a.classForCoder, NSMutableArray.self))
    r.record("is_own_class", same(a.classForCoder, F10CoderMutableArray.self))
}
