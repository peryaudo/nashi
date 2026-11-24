// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_empty_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x/y.z") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathExtension("")
    r.record("absoluteString", v.absoluteString)
}
