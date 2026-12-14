// SPDX-License-Identifier: Apache-2.0
// F10: classForKeyedArchiver of an application NSArray subclass whose classForCoder answers itself.
import Foundation
import ProbeKit

/// Whether a class is the one given, compared by identity.
private func same(_ c: AnyClass, _ d: AnyClass) -> Bool { ObjectIdentifier(c) == ObjectIdentifier(d) }

/// An NSArray subclass with the two primitive methods over a fixed list.
@objc(NashiF10SelfArray)
final class F10SelfArray: NSArray {
    override var count: Int { ["a", "b"].count }
    override func object(at index: Int) -> Any { ["a", "b"][index] }
    override var classForCoder: AnyClass { F10SelfArray.self }
}

func probe_Foundation_NSArray_f10_keyed_class_array_subclass_self(_ r: Recorder) {
    let a: NSArray = F10SelfArray()
    let c: AnyClass? = a.classForKeyedArchiver
    r.record("is_nil", c == nil)
    guard let c else { return }
    r.record("is_nsarray", same(c, NSArray.self))
    r.record("is_nsmutablearray", same(c, NSMutableArray.self))
    r.record("is_own_class", same(c, F10SelfArray.self))
}
