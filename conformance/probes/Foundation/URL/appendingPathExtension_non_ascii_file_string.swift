// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_non_ascii_file_string(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/a/b") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathExtension("t\u{E9}xt")
    r.record("absoluteString", v.absoluteString)
}
