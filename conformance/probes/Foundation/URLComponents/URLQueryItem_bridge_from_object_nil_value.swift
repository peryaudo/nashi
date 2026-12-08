// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_bridge_from_object_nil_value(_ r: Recorder) {
    let o = NSURLQueryItem(name: "k", value: nil)
    let item = o as URLQueryItem
    r.record("name", item.name)
    r.record("valueIsNil", item.value == nil)
    r.record("equal", item == URLQueryItem(name: "k", value: nil))
}
