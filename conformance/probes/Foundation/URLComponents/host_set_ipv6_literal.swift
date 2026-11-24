// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_host_set_ipv6_literal(_ r: Recorder) {
    var c = URLComponents()
    c.scheme = "http"
    c.host = "[::1]"
    r.record("host", c.host)
    r.record("encodedHost", c.encodedHost)
    r.record("string", c.string)
}
