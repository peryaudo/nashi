// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_append_path_query_and_fragment_kept(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b?q=1#f") else {
        r.record("parsed", false)
        return
    }
    var v = u
    v.append(path: "c")
    r.record("absoluteString", v.absoluteString)
}
