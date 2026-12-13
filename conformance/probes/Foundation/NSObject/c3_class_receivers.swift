// SPDX-License-Identifier: Apache-2.0
// C3: class objects as receivers of isKind and isMember, through a cast to NSObjectProtocol.
import Foundation
import ProbeKit

private class Sub: NSObject {}
private final class SubSub: Sub {}
private final class Sibling: NSObject {}


func probe_Foundation_NSObject_c3_class_receivers(_ r: Recorder) {
    let c: AnyObject = Sub.self
    guard let p = c as? NSObjectProtocol else {
        r.record("cast_succeeds", false)
        return
    }
    r.record("cast_succeeds", true)
    r.record("kind_nsobject", p.isKind(of: NSObject.self))
    r.record("kind_sub", p.isKind(of: Sub.self))
    r.record("member_sub", p.isMember(of: Sub.self))
    r.record("member_nsobject", p.isMember(of: NSObject.self))
}
