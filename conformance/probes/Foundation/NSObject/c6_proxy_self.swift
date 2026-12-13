// SPDX-License-Identifier: Apache-2.0
// C6: isProxy() and self().
import Foundation
import ProbeKit

private class Sub: NSObject {}
private final class SubSub: Sub {}
private final class Sibling: NSObject {}


func probe_Foundation_NSObject_c6_proxy_self(_ r: Recorder) {
    let a = NSObject()
    let s = Sub()
    r.record("nsobject_proxy", a.isProxy())
    r.record("sub_proxy", s.isProxy())
    r.record("self_nsobject", a.`self`() === a)
    r.record("self_sub", s.`self`() === s)
}
