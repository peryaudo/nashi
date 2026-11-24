// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedHost_set(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    c.percentEncodedHost = "ex%61mple.org"
    r.record("percentEncodedHost", c.percentEncodedHost)
    r.record("host", c.host)
    r.record("string", c.string)
}
