// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_scheme_set_replaces(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/p") else {
        r.record("parsed", false)
        return
    }
    c.scheme = "ftp"
    r.record("scheme", c.scheme)
    r.record("string", c.string)
}
