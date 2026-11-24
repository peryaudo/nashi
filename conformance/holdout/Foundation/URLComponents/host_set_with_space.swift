// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_host_set_with_space(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "http"
    c.host = "a b"
    r.record("host", c.host)
    r.record("encodedHost", c.encodedHost)
    r.record("percentEncodedHost", c.percentEncodedHost)
    r.record("string", c.string)
}
