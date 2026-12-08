// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_space_filePath_other(_ r: Recorder) {
    let u = URL(filePath: "/probe/x/y")
    let v = u.appendingPathExtension("m d")
    r.record("absoluteString", v.absoluteString)
}
