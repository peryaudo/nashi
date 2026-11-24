// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_path_then_deletingLastPathComponent(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(path: "c/d").deletingLastPathComponent()
    r.record("absoluteString", v.absoluteString)
}
