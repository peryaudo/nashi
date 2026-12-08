// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_deletingLastPathComponent_file_double_dot_last(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/a/..") else {
        r.record("parsed", false)
        return
    }
    let v = u.deletingLastPathComponent()
    r.record("absoluteString", v.absoluteString)
}
