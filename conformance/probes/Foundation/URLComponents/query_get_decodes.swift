// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_query_get_decodes(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/?a=1%202&b=%26") else {
        r.record("parsed", false)
        return
    }
    r.record("query", c.query)
    r.record("percentEncodedQuery", c.percentEncodedQuery)
}
