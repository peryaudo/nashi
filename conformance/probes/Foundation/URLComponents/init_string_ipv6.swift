// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_init_string_ipv6(_ r: Recorder) {
    guard let c = URLComponents(string: "http://[::1]:8080/x") else {
        r.record("parsed", false)
        return
    }
    r.record("host", c.host)
    r.record("port", c.port)
    r.record("percentEncodedHost", c.percentEncodedHost)
    r.record("path", c.path)
}
