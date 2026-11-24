// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_port_ipv6_host(_ r: Recorder) {
    guard let u = URL(string: "http://[::1]:9000/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.port)
}
