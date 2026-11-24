// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_components_hint_not_directory_trailing_slash(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(components: "c", "d/", directoryHint: .notDirectory)
    r.record("absoluteString", v.absoluteString)
}
