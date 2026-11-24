// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendPathExtension_dot_dot_last_component(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/..") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.appendPathExtension("txt")
    r.record("absoluteString", v.absoluteString)
}
