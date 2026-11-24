// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_query_method_false_invalid_utf8_other(_ r: Recorder) {
    guard let u = URL(string: "http://example.org/?%C3%28") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.query(percentEncoded: false))
}
