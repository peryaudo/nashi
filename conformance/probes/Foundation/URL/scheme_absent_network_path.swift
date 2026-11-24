// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_scheme_absent_network_path(_ r: Recorder) {
    guard let u = URL(string: "//example.com/a") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.scheme)
}
