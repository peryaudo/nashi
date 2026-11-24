// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_left_to_right_override_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x/y") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathExtension("\u{202D}md")
    r.record("absoluteString", v.absoluteString)
}
