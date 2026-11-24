// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_components_slash_inside_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(components: "y", "z/w")
    r.record("absoluteString", v.absoluteString)
}
