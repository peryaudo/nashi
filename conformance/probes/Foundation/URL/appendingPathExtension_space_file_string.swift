// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_space_file_string(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/a/b") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathExtension("t xt")
    r.record("absoluteString", v.absoluteString)
}
