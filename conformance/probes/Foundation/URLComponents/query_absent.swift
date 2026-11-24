// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_query_absent(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("queryIsNil", c.query == nil)
}
