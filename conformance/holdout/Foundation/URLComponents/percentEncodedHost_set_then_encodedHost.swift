// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_percentEncodedHost_set_then_encodedHost(_ r: Recorder) {
    var c = URLComponents()
    c.percentEncodedHost = "a%20b.example"
    r.record("encodedHost", c.encodedHost)
    r.record("host", c.host)
}
