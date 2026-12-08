// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathExtension_file_root_other(_ r: Recorder) {
    guard let u = URL(string: "file:///") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathExtension("md")
    r.record("absoluteString", v.absoluteString)
}
