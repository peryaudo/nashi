// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_query_method_false_encoded_ampersand(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/?a=%26b") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.query(percentEncoded: false))
}
