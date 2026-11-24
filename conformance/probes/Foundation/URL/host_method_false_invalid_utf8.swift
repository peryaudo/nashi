// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_host_method_false_invalid_utf8(_ r: Recorder) {
    guard let u = URL(string: "http://%FF.example.com/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.host(percentEncoded: false))
}
