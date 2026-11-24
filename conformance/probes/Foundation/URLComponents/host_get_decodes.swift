// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_host_get_decodes(_ r: Recorder) {
    guard let c = URLComponents(string: "http://ex%61mple.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("host", c.host)
    r.record("percentEncodedHost", c.percentEncodedHost)
    r.record("encodedHost", c.encodedHost)
}
