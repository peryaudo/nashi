// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_query_set_nil(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/?a=1#f") else {
        r.record("parsed", false)
        return
    }
    c.query = nil
    r.record("query", c.query)
    r.record("string", c.string)
}
