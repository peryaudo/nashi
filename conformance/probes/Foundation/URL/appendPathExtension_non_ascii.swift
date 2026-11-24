// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendPathExtension_non_ascii(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.appendPathExtension("\u{E9}t\u{E9}")
    r.record("absoluteString", v.absoluteString)
}
