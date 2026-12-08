// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_right_to_left_mark_filePath(_ r: Recorder) {
    let u = URL(filePath: "/nashi/a/b")
    let v = u.appendingPathExtension("t\u{200F}xt")
    r.record("absoluteString", v.absoluteString)
}
