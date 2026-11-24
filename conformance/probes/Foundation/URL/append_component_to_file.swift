// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_component_to_file(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/dir") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(component: "c d")
    r.record("absoluteString", v.absoluteString)
}
