// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_lastPathComponent_file_directory(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/dir.d/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.lastPathComponent)
}
