// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_subclass_override_built(_ r: Recorder) {
    final class Sub: NSURLQueryItem {
        override var name: String { "over-n" }
        override var value: String? { "over-v" }
    }
    let s = Sub(name: "n", value: "v")
    r.record("built", true)
    r.record("overrideName", s.name)
    r.record("overrideValue", s.value)
    withExtendedLifetime(s) {}
}
