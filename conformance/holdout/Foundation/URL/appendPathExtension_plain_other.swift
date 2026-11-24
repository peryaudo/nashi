// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendPathExtension_plain_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x/readme") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.appendPathExtension("md")
    r.record("absoluteString", v.absoluteString)
}
