// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_query_method_true_slash_and_colon(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/?u=http://x/y") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.query(percentEncoded: true))
}
