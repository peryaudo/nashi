// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_subclass_override_convert(_ r: Recorder) {
    final class Sub: NSURLQueryItem {
        override var name: String { "over-n" }
        override var value: String? { "over-v" }
    }
    let s = Sub(name: "n", value: "v")
    r.record("built", true)
    let v = s as NSURLQueryItem as URLQueryItem
    r.record("converted", true)
    r.record("name", v.name)
    r.record("value", v.value)
    r.record("equalsOverride", v == URLQueryItem(name: "over-n", value: "over-v"))
    withExtendedLifetime((s, v)) {}
}
