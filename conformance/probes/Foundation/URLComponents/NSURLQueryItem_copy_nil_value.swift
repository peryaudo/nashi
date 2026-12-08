// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_copy_nil_value(_ r: Recorder) {
    let item = NSURLQueryItem(name: "n", value: nil)
    guard let copied = item.copy(with: nil) as? NSURLQueryItem else {
        r.record("isNSURLQueryItem", false)
        return
    }
    r.record("isNSURLQueryItem", true)
    r.record("valueIsNil", copied.value == nil)
}
