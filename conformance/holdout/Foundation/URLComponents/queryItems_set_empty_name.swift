// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_queryItems_set_empty_name(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.queryItems = [URLQueryItem(name: "", value: "v"), URLQueryItem(name: "", value: nil)]
    r.record("percentEncodedQuery", c.percentEncodedQuery)
}
