// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_query_plus_sign_kept(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/?a+b") else {
        r.record("parsed", false)
        return
    }
    r.record("query", c.query)
}
