// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_encodedHost_set_punycode(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "http"
    c.encodedHost = "xn--bcher-kva.example"
    r.record("encodedHost", c.encodedHost)
    r.record("host", c.host)
    r.record("string", c.string)
}
