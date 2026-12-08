// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_subclass_convert_fields(_ r: Recorder) {
    final class Sub: NSURLQueryItem {}
    let s = Sub(name: "n", value: "v")
    r.record("built", true)
    let v = s as NSURLQueryItem as URLQueryItem
    r.record("converted", true)
    r.record("name", v.name)
    r.record("value", v.value)
    r.record("equalsPlain", v == URLQueryItem(name: "n", value: "v"))
    withExtendedLifetime((s, v)) {}
}
