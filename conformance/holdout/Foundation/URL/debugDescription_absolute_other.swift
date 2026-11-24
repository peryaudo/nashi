// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_debugDescription_absolute_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x") else {
        r.record("parsed", false)
        return
    }
    r.record("debugDescription", u.debugDescription)
    r.record("reflecting", String(reflecting: u))
}
