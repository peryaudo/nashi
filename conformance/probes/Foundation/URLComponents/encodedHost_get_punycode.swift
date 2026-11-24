// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_encodedHost_get_punycode(_ r: Recorder) {
    guard let c = URLComponents(string: "http://xn--bcher-kva.example/") else {
        r.record("parsed", false)
        return
    }
    r.record("encodedHost", c.encodedHost)
    r.record("host", c.host)
    r.record("percentEncodedHost", c.percentEncodedHost)
}
