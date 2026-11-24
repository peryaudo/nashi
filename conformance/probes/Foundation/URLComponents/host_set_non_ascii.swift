// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_host_set_non_ascii(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "http"
    c.host = "b\u{FC}cher.example"
    r.record("host", c.host)
    r.record("encodedHost", c.encodedHost)
    r.record("percentEncodedHost", c.percentEncodedHost)
    r.record("string", c.string)
}
