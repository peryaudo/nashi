// SPDX-License-Identifier: Apache-2.0
// F10: classForCoder of an application NSArray subclass that inherits it.
import Foundation
import ProbeKit

/// Whether a class is the one given, compared by identity.
private func same(_ c: AnyClass, _ d: AnyClass) -> Bool { ObjectIdentifier(c) == ObjectIdentifier(d) }

/// An NSArray subclass with the two primitive methods over a fixed list.
@objc(NashiF10CoderArray)
final class F10CoderArray: NSArray {
    override var count: Int { ["a", "b"].count }
    override func object(at index: Int) -> Any { ["a", "b"][index] }
}

func probe_Foundation_NSArray_f10_class_for_coder_array_subclass(_ r: Recorder) {
    let a: NSArray = F10CoderArray()
    r.record("is_nsarray", same(a.classForCoder, NSArray.self))
    r.record("is_nsmutablearray", same(a.classForCoder, NSMutableArray.self))
    r.record("is_own_class", same(a.classForCoder, F10CoderArray.self))
}
