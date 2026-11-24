// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_component_then_lastPathComponent_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(component: "y/z w")
    r.record("lastPathComponent", v.lastPathComponent)
    r.record("pathComponents", v.pathComponents)
}
