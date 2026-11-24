// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_port_plain_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org:444/x") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.port)
}
