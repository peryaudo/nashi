// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_query_with_question_mark_and_slash(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/?a?b/c") else {
        r.record("parsed", false)
        return
    }
    r.record("query", c.query)
}
