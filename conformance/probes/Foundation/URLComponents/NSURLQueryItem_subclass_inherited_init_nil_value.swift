// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_subclass_inherited_init_nil_value(_ r: Recorder) {
    final class Sub: NSURLQueryItem {}
    let s = Sub(name: "n", value: nil)
    r.record("name", s.name)
    r.record("value", s.value)
    withExtendedLifetime(s) {}
}
