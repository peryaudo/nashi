// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_port_beyond_16_bits_other(_ r: Recorder) {
    guard let u = URL(string: "http://example.org:100000/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.port)
}
