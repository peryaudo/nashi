// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_component_semicolon_and_reserved(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(component: "c;d=e&f+g:h@i")
    r.record("absoluteString", v.absoluteString)
}
