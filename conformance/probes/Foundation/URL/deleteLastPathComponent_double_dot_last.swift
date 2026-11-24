// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_deleteLastPathComponent_double_dot_last(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/..") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.deleteLastPathComponent()
    r.record("absoluteString", v.absoluteString)
}
