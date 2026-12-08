// SPDX-License-Identifier: Apache-2.0
// B14: a set holding an NSMutableDictionary, read as Set<AnyHashable>: whether the member's base is a Swift dictionary or the NSDictionary.
import Foundation
import ProbeKit

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

/// Whether two values are one object.
private func same(_ a: Any?, _ b: Any?) -> Bool {
    guard let a, let b else { return false }
    return (a as AnyObject) === (b as AnyObject)
}

func probe_Foundation_NSSet_b14_dictionary_member_base(_ r: Recorder) {
    let d = NSMutableDictionary(dictionary: ["k": NSNumber(value: 1)])
    let s = NSSet(array: [d])
    let any = (s as! Set<AnyHashable>).first!
    r.record("base_is_swift_dictionary", any.base is [AnyHashable: Any])
    r.record("base_is_nsdictionary", any.base is NSDictionary)
    r.record("base_is_original", same(any.base, d))
}
