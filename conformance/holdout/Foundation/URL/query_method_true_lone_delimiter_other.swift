// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_query_method_true_lone_delimiter_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/p?#f") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.query(percentEncoded: true))
}
