// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_deletingLastPathComponent_semicolon_parameters(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b.txt;v=1.2") else {
        r.record("parsed", false)
        return
    }
    let v = u.deletingLastPathComponent()
    r.record("absoluteString", v.absoluteString)
}
