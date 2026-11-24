// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_component_non_ascii_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x/y") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(component: "\u{65E5}\u{672C}")
    r.record("absoluteString", v.absoluteString)
}
