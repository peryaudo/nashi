// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_component_to_empty_relative_path_with_fragment(_ r: Recorder) {
    guard let u = URL(string: "#f") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(component: "c")
    r.record("absoluteString", v.absoluteString)
}
