// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_component_to_empty_relative_path_with_fragment(_ r: Recorder) {
    guard let u = URL(string: "#f") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(component: "c")
    r.record("absoluteString", v.absoluteString)
}
