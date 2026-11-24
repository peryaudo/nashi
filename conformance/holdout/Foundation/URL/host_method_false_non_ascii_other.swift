// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_host_method_false_non_ascii_other(_ r: Recorder) {
    guard let u = URL(string: "http://caf\u{E9}.example/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.host(percentEncoded: false))
}
