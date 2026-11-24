// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_component_trailing_slash_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x/y") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(component: "z/")
    r.record("absoluteString", v.absoluteString)
}
