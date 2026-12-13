// SPDX-License-Identifier: Apache-2.0
// S8: nil assigned to a Selector property through its setter.
import Foundation
import ProbeKit

private final class Holder: NSObject {
    @objc var item: Selector? = nil
    var hooks: [String] = []

    override func setNilValueForKey(_ key: String) {
        hooks.append("nil_value:" + key)
    }

    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        hooks.append("undefined_key:" + key)
    }
}

func probe_Foundation_KVC_s8_nil_to_selector_setter_other(_ r: Recorder) {
    let initial = unsafeBitCast(NSSelectorFromString("first:second:"), to: UnsafeMutableRawPointer.self)
    let o = Holder()
    o.item = unsafeBitCast(initial, to: Selector.self)
    o.setValue(nil, forKey: "item")
    let stored: UnsafeMutableRawPointer? = o.item.map { unsafeBitCast($0, to: UnsafeMutableRawPointer.self) }
    r.record("hooks", o.hooks)
    r.record("unchanged", stored == initial)
    r.record("is_nil", stored == nil)
}
