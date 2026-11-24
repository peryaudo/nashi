// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendPathExtension_right_to_left_mark(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.appendPathExtension("t\u{200F}xt")
    r.record("absoluteString", v.absoluteString)
}
