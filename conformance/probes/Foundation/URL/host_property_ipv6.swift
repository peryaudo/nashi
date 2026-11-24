// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_host_property_ipv6(_ r: Recorder) {
    guard let u = URL(string: "http://[fe80::1]:80/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.host)
}
