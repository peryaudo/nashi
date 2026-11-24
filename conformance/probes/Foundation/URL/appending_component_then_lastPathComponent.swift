// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_component_then_lastPathComponent(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(component: "c/d")
    r.record("lastPathComponent", v.lastPathComponent)
    r.record("pathComponents", v.pathComponents)
}
