// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_query_method_false_fragment_only_reference_to_base(_ r: Recorder) {
    guard let base = URL(string: "http://h.example/a/b?bq") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "#y", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.query(percentEncoded: false))
}
