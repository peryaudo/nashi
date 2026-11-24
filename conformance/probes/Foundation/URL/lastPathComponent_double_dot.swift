// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_lastPathComponent_double_dot(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/..") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.lastPathComponent)
}
