// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_left_to_right_mark_other(_ r: Recorder) {
    guard let u = URL(string: "http://example.org/x/y") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathExtension("m\u{200E}d")
    r.record("absoluteString", v.absoluteString)
}
