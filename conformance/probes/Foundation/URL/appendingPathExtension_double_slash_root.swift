// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_double_slash_root(_ r: Recorder) {
    guard let u = URL(string: "http://example.com//") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathExtension("txt")
    r.record("absoluteString", v.absoluteString)
}
