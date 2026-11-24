// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_port_relative_to_base(_ r: Recorder) {
    guard let base = URL(string: "http://example.com:81/a/b") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "c", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.port)
}
