// SPDX-License-Identifier: Apache-2.0
// F10: classForKeyedArchiver of an NSArray subclass of three whose classForCoder answers itself.
import Foundation
import ProbeKit

/// Whether a class is the one given, compared by identity.
private func same(_ c: AnyClass, _ d: AnyClass) -> Bool { ObjectIdentifier(c) == ObjectIdentifier(d) }

/// An NSArray subclass with the two primitive methods over a fixed list.
@objc(NashiF10SelfArrayOther)
final class F10SelfArrayOther: NSArray {
    override var count: Int { ["x", "y", "z"].count }
    override func object(at index: Int) -> Any { ["x", "y", "z"][index] }
    override var classForCoder: AnyClass { F10SelfArrayOther.self }
}

func probe_Foundation_NSArray_f10_keyed_class_array_subclass_self_other(_ r: Recorder) {
    let a: NSArray = F10SelfArrayOther()
    let c: AnyClass? = a.classForKeyedArchiver
    r.record("is_nil", c == nil)
    guard let c else { return }
    r.record("is_nsarray", same(c, NSArray.self))
    r.record("is_nsmutablearray", same(c, NSMutableArray.self))
    r.record("is_own_class", same(c, F10SelfArrayOther.self))
}
