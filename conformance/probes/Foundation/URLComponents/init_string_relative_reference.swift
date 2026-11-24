// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_string_relative_reference(_ r: Recorder) {
    guard let c = URLComponents(string: "a/b?x#y") else {
        r.record("parsed", false)
        return
    }
    r.record("scheme", c.scheme)
    r.record("host", c.host)
    r.record("path", c.path)
    r.record("query", c.query)
    r.record("fragment", c.fragment)
}
