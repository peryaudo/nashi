// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_NSURLQueryItem_fields_in_components(_ r: Recorder) {
    let item = NSURLQueryItem(name: "a b", value: "c&d")
    var c = URLComponents()
    c.queryItems = [URLQueryItem(name: item.name, value: item.value)]
    r.record("percentEncodedQuery", c.percentEncodedQuery)
}
