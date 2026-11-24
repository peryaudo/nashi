// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_queryItems_set_empty_array(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.queryItems = []
    r.record("query", c.query)
    r.record("string", c.string)
    r.record("count", c.queryItems?.count)
}
