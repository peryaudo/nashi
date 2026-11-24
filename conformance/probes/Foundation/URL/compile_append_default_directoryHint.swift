// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_compile_append_default_directoryHint(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(path: "a")
    v.append(component: "b")
    v.append(components: "c", "d")
    let w: URL = v.appending(path: "e").appending(component: "f").appending(components: "g", "h")
    _ = w
    r.record("compiled", true)
}
