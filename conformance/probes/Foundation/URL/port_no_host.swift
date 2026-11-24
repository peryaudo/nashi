// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_port_no_host(_ r: Recorder) {
    guard let u = URL(string: "/a:80/b") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.port)
}
