// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_port_relative_to_base_other(_ r: Recorder) {
    guard let base = URL(string: "https://example.org:8443/a") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "#f", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.port)
}
