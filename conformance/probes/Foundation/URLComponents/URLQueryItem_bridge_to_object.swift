// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_URLQueryItem_bridge_to_object(_ r: Recorder) {
    let item = URLQueryItem(name: "a b&c", value: "d=e%")
    let o = item as NSURLQueryItem
    r.record("name", o.name)
    r.record("value", o.value)
    r.record("isExactlyNSURLQueryItem", type(of: o) == NSURLQueryItem.self)
}
