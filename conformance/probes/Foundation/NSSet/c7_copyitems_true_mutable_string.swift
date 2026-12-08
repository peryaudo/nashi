// SPDX-License-Identifier: Apache-2.0
// C7: init(set:copyItems: true) on a set holding an NSMutableString: the copy's class and text after the original is appended to.
import Foundation
import ProbeKit

/// An NSMutableString of a Swift string.
private func mstr(_ s: String) -> NSMutableString { NSMutableString(string: s) }

/// Whether an object is an instance of the class or of a subclass of it.
private func kind(_ o: Any?, _ c: AnyClass) -> Bool { (o as? NSObject)?.isKind(of: c) ?? false }

func probe_Foundation_NSSet_c7_copyitems_true_mutable_string(_ r: Recorder) {
    let m = mstr("a")
    let src = NSSet(array: [m])
    let s = NSSet(set: src as! Set<AnyHashable>, copyItems: true)
    m.append("b")
    let x = s.anyObject()
    r.record("is_nsmutablestring", kind(x, NSMutableString.self))
    r.record("text", x as? String)
}
