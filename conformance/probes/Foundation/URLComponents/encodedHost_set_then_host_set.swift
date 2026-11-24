// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_encodedHost_set_then_host_set(_ r: Recorder) {
    var c = URLComponents()
    c.encodedHost = "first.example"
    c.host = "second.example"
    r.record("encodedHost", c.encodedHost)
    r.record("host", c.host)
}
