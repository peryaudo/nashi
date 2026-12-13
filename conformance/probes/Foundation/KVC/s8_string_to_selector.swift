// SPDX-License-Identifier: Apache-2.0
// S8: a Selector setter given an NSString that spells a selector.
import Foundation
import ProbeKit

private final class SelectorHolder: NSObject {
    @objc var sel: Selector? = nil
    var undefined: [String] = []

    override func setValue(_ value: Any?, forUndefinedKey key: String) {
        undefined.append(key)
    }
}

func probe_Foundation_KVC_s8_string_to_selector(_ r: Recorder) {
    let initial = NSSelectorFromString("oldName")
    let spelled = NSSelectorFromString("newName:")
    let o = SelectorHolder()
    o.sel = initial
    o.setValue("newName:" as NSString, forKey: "sel")
    r.record("undefined_keys", o.undefined)
    r.record("unchanged", o.sel == initial)
    r.record("is_nil", o.sel == nil)
    r.record("is_spelled_selector", o.sel == spelled)
}
