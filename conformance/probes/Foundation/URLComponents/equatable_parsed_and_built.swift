// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_equatable_parsed_and_built(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com/p?q#f") else {
        r.record("parsed", false)
        return
    }
    var b = URLComponents()
    b.scheme = "http"
    b.host = "example.com"
    b.path = "/p"
    b.query = "q"
    b.fragment = "f"
    r.record("equal", c == b)
    r.record("hashEqual", c.hashValue == b.hashValue)
}
