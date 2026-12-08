// SPDX-License-Identifier: Apache-2.0
// C7: init(set:copyItems: true) on a set holding an NSMutableArray of an NSMutableString: the class of each level.
import Foundation
import ProbeKit

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_c7_copyitems_true_two_levels(_ r: Recorder) {
    let inner = mstr("a")
    let arr = NSMutableArray(array: [inner])
    let src = NSSet(array: [arr])
    let s = NSSet(set: src as! Set<AnyHashable>, copyItems: true)
    let first = s.anyObject()
    r.record("first_is_nsmutablearray", kind(first, NSMutableArray.self))
    let second = (first as? NSArray)?.firstObject
    r.record("second_is_nsmutablestring", kind(second, NSMutableString.self))
    r.record("second_is_original", same(second, inner))
}
