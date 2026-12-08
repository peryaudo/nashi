// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_init_nil_value(_ r: Recorder) {
    let item = NSURLQueryItem(name: "n", value: nil)
    r.record("name", item.name)
    r.record("valueIsNil", item.value == nil)
}
