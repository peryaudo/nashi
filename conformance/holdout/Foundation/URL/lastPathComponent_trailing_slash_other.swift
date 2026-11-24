// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_lastPathComponent_trailing_slash_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/dir.d/") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.lastPathComponent)
}
