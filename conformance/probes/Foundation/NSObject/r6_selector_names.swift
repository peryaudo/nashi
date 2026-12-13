// SPDX-License-Identifier: Apache-2.0
// R6: NSStringFromSelector of several selector forms.
import Foundation
import ProbeKit

private final class Sub: NSObject {
    @objc func greet() {}
    @objc func greet(_ a: Any, with b: Any) {}
    @objc(customName:) func x(_ a: Any) {}
    @objc var prop: Int = 0
}

func probe_Foundation_NSObject_r6_selector_names(_ r: Recorder) {
    r.record("isEqual", NSStringFromSelector(#selector(NSObject.isEqual(_:))))
    r.record("greet", NSStringFromSelector(#selector(Sub.greet as (Sub) -> () -> Void)))
    r.record("greet_with", NSStringFromSelector(#selector(Sub.greet(_:with:))))
    r.record("custom", NSStringFromSelector(#selector(Sub.x(_:))))
    r.record("getter", NSStringFromSelector(#selector(getter: Sub.prop)))
    r.record("setter", NSStringFromSelector(#selector(setter: Sub.prop)))
    r.record("two_args", NSStringFromSelector(Selector("a:b:")))
    r.record("empty", NSStringFromSelector(Selector("")))
}
