// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_baseURL_empty_reference_to_base(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b?q") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.baseURL?.absoluteString)
}
