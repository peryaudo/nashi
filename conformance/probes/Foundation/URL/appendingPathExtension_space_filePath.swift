// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_space_filePath(_ r: Recorder) {
    let u = URL(filePath: "/nashi/a/b")
    let v = u.appendingPathExtension("t xt")
    r.record("absoluteString", v.absoluteString)
}
