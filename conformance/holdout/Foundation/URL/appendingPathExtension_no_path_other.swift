// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_no_path_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathExtension("html")
    r.record("absoluteString", v.absoluteString)
}
