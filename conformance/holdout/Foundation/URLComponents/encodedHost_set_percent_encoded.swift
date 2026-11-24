// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_encodedHost_set_percent_encoded(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "http"
    c.encodedHost = "a%20b"
    r.record("encodedHost", c.encodedHost)
    r.record("host", c.host)
    r.record("string", c.string)
}
