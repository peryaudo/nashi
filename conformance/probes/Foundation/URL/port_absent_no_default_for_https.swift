// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_port_absent_no_default_for_https(_ r: Recorder) {
    guard let u = URL(string: "https://example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.port)
}
