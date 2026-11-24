// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_port_leading_zeros(_ r: Recorder) {
    guard let u = URL(string: "http://example.com:0080/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.port)
}
