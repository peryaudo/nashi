// SPDX-License-Identifier: Apache-2.0
// N6: which of the block class names coincide (no capture, capture, copies of each).
import Foundation
import ProbeKit

func probe_Foundation_BlockClasses_n6_names_compare(_ r: Recorder) {
    let b1: @convention(block) () -> Void = { }
    let o1 = unsafeBitCast(b1, to: AnyObject.self)
    var m = 1
    let b2: @convention(block) () -> Void = { m += 1 }
    let o2 = unsafeBitCast(b2, to: AnyObject.self)
    let c1 = (o1 as! NSObject).copy() as AnyObject
    let c2 = (o2 as! NSObject).copy() as AnyObject
    let a = NSStringFromClass(type(of: o1))
    let b = NSStringFromClass(type(of: o2))
    let c = NSStringFromClass(type(of: c2))
    let d = NSStringFromClass(type(of: c1))
    r.record("nocap_eq_cap", a == b)
    r.record("cap_eq_copy", b == c)
    r.record("nocap_eq_copynocap", a == d)
    r.record("copy_eq_copynocap", c == d)
    r.record("m", m)
}
