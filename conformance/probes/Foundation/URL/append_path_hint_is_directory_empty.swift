// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_path_hint_is_directory_empty(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(path: "", directoryHint: .isDirectory)
    r.record("absoluteString", v.absoluteString)
}
