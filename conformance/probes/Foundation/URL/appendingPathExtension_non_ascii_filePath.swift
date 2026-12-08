// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_non_ascii_filePath(_ r: Recorder) {
    let u = URL(filePath: "/nashi/a/b")
    let v = u.appendingPathExtension("t\u{E9}xt")
    r.record("absoluteString", v.absoluteString)
}
