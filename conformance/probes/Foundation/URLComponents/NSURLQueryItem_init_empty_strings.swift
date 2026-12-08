// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_init_empty_strings(_ r: Recorder) {
    let item = NSURLQueryItem(name: "", value: "")
    r.record("name", item.name)
    r.record("valueIsNil", item.value == nil)
    r.record("value", item.value)
}
