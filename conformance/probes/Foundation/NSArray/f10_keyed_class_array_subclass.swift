// SPDX-License-Identifier: Apache-2.0
// F10: classForKeyedArchiver of an application NSArray subclass that inherits classForCoder.
import Foundation
import ProbeKit

/// Whether a class is the one given, compared by identity.
private func same(_ c: AnyClass, _ d: AnyClass) -> Bool { ObjectIdentifier(c) == ObjectIdentifier(d) }

/// An NSArray subclass with the two primitive methods over a fixed list.
@objc(NashiF10KeyedArray)
final class F10KeyedArray: NSArray {
    override var count: Int { ["a", "b"].count }
    override func object(at index: Int) -> Any { ["a", "b"][index] }
}

func probe_Foundation_NSArray_f10_keyed_class_array_subclass(_ r: Recorder) {
    let a: NSArray = F10KeyedArray()
    let c: AnyClass? = a.classForKeyedArchiver
    r.record("is_nil", c == nil)
    guard let c else { return }
    r.record("is_nsarray", same(c, NSArray.self))
    r.record("is_nsmutablearray", same(c, NSMutableArray.self))
    r.record("is_own_class", same(c, F10KeyedArray.self))
}
