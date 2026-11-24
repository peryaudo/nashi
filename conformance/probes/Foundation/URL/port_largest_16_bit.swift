// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_port_largest_16_bit(_ r: Recorder) {
    guard let u = URL(string: "http://example.com:65535/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.port)
}
