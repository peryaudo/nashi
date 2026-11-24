// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_query_method_false_mailto_headers(_ r: Recorder) {
    guard let u = URL(string: "mailto:a@example.com?subject=Hi%20there") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.query(percentEncoded: false))
}
