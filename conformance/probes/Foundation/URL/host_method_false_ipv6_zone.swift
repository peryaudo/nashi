// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_host_method_false_ipv6_zone(_ r: Recorder) {
    guard let u = URL(string: "http://[fe80::1%25en0]/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.host(percentEncoded: false))
}
