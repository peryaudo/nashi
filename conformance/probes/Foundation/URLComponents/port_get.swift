// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_port_get(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com:8080/") else {
        r.record("parsed", false)
        return
    }
    r.record("port", c.port)
}
