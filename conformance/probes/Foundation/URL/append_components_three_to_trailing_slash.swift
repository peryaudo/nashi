// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_components_three_to_trailing_slash(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(components: "b", "c", "d")
    r.record("absoluteString", v.absoluteString)
}
