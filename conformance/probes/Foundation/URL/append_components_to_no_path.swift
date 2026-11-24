// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_components_to_no_path(_ r: Recorder) {
    guard let u = URL(string: "http://example.com") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(components: "a", "b")
    r.record("absoluteString", v.absoluteString)
}
