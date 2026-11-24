// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_query_method_false_absent(_ r: Recorder) {
    guard let u = URL(string: "/only/a/path") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.query(percentEncoded: false))
}
