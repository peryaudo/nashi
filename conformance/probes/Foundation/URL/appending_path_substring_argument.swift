// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_path_substring_argument(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    let text = "xx/c/d"
    let v = u.appending(path: text.dropFirst(3))
    r.record("absoluteString", v.absoluteString)
}
