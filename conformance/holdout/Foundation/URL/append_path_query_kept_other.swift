// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_path_query_kept_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x?k=v") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(path: "y")
    r.record("absoluteString", v.absoluteString)
}
