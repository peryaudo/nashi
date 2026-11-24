// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_components_space_and_non_ascii(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(components: "c d", "caf\u{E9}")
    r.record("absoluteString", v.absoluteString)
}
