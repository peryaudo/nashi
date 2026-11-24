// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_host_ipv6_zone(_ r: Recorder) {
    guard let c = URLComponents(string: "http://[fe80::1%25en0]/") else {
        r.record("parsed", false)
        return
    }
    r.record("host", c.host)
    r.record("encodedHost", c.encodedHost)
    r.record("percentEncodedHost", c.percentEncodedHost)
}
