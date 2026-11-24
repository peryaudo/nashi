// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_string_empty_query_and_fragment(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "http"
    c.host = "example.com"
    c.query = ""
    c.fragment = ""
    r.record("string", c.string)
}
