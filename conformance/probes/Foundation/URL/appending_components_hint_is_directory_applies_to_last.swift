// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_components_hint_is_directory_applies_to_last(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(components: "c", "d", directoryHint: .isDirectory)
    r.record("absoluteString", v.absoluteString)
}
