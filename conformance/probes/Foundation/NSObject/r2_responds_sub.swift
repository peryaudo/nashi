// SPDX-License-Identifier: Apache-2.0
// R2: responds(to:) of a subclass for @objc and non-@objc members.
import Foundation
import ProbeKit

private final class Sub: NSObject {
    @objc func greet() {}
    func plain() {}
    @objc var prop: Int = 0
    var hidden: Int = 0
}

func probe_Foundation_NSObject_r2_responds_sub(_ r: Recorder) {
    let o = Sub()
    r.record("greet", o.responds(to: #selector(Sub.greet)))
    r.record("plain", o.responds(to: Selector("plain")))
    r.record("prop_getter", o.responds(to: #selector(getter: Sub.prop)))
    r.record("prop_setter", o.responds(to: #selector(setter: Sub.prop)))
    r.record("hidden_getter", o.responds(to: Selector("hidden")))
    r.record("greet_wrong_arity", o.responds(to: Selector("greet:")))
}
