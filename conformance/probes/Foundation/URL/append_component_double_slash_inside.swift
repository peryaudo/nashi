// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_component_double_slash_inside(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(component: "c//d")
    r.record("absoluteString", v.absoluteString)
}
