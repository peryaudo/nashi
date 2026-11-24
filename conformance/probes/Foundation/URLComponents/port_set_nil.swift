// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_port_set_nil(_ r: Recorder) {
    guard var c = URLComponents(string: "http://example.com:8080/") else {
        r.record("parsed", false)
        return
    }
    c.port = nil
    r.record("port", c.port)
    r.record("string", c.string)
}
