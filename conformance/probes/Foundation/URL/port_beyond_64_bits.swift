// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_port_beyond_64_bits(_ r: Recorder) {
    guard let u = URL(string: "http://example.com:99999999999999999999/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.port)
}
