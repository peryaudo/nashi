// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendPathExtension_trailing_slash(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/dir/") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.appendPathExtension("d")
    r.record("absoluteString", v.absoluteString)
}
