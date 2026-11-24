// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_path_space_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(path: "one two three")
    r.record("absoluteString", v.absoluteString)
}
