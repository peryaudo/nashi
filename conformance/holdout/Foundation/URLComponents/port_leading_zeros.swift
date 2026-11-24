// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_port_leading_zeros(_ r: Recorder) {
    guard let c = URLComponents(string: "http://example.com:0080/") else {
        r.record("parsed", false)
        return
    }
    r.record("port", c.port)
    r.record("string", c.string)
}
