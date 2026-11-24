// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_queryItems_after_query_set(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.query = "x=1&y&z=a b"
    r.record("queryItems", c.queryItems?.map { [$0.name, $0.value] })
}
