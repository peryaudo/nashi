// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_subclass_convert_nil_value(_ r: Recorder) {
    final class Sub: NSURLQueryItem {}
    let s = Sub(name: "k", value: nil)
    r.record("built", true)
    let v = s as NSURLQueryItem as URLQueryItem
    r.record("converted", true)
    r.record("name", v.name)
    r.record("valueIsNil", v.value == nil)
    withExtendedLifetime((s, v)) {}
}
