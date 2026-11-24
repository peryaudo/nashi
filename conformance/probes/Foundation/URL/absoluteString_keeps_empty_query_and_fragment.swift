// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_absoluteString_keeps_empty_query_and_fragment(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/?#") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.absoluteString)
}
