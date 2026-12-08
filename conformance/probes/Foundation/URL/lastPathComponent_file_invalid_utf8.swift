// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_lastPathComponent_file_invalid_utf8(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/a%FFb") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.lastPathComponent)
}
