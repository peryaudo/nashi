// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_subclass_copy_fields(_ r: Recorder) {
    final class Sub: NSURLQueryItem {}
    let s = Sub(name: "n", value: "v")
    guard let copied = s.copy(with: nil) as? NSURLQueryItem else {
        r.record("isNSURLQueryItem", false)
        return
    }
    r.record("isNSURLQueryItem", true)
    r.record("name", copied.name)
    r.record("value", copied.value)
    withExtendedLifetime((s, copied)) {}
}
