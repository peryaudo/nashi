// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appendingPathComponent_isDirectory_file_true(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/dir") else {
        r.record("parsed", false)
        return
    }
    let v = u.appendingPathComponent("sub", isDirectory: true)
    r.record("absoluteString", v.absoluteString)
}
