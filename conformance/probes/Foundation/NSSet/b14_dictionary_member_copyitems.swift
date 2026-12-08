// SPDX-License-Identifier: Apache-2.0
// B14: init(set:copyItems: true) on a Set<AnyHashable> cast from a set holding an NSMutableDictionary: the class of the copy and whether it is the original.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_b14_dictionary_member_copyitems(_ r: Recorder) {
    let d = NSMutableDictionary(dictionary: ["k": NSNumber(value: 1)])
    let src = NSSet(array: [d])
    let s = NSSet(set: src as! Set<AnyHashable>, copyItems: true)
    let first = s.anyObject()
    r.record("count", s.count)
    r.record("is_nsdictionary", kind(first, NSDictionary.self))
    r.record("is_nsmutabledictionary", kind(first, NSMutableDictionary.self))
    r.record("is_original", same(first, d))
    r.record("value_k", ((first as? NSDictionary)?["k"] as? NSNumber)?.intValue ?? -1)
}
