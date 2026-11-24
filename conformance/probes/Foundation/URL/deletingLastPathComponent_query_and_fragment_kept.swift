// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_deletingLastPathComponent_query_and_fragment_kept(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b.txt?q=1.5#f.g") else {
        r.record("parsed", false)
        return
    }
    let v = u.deletingLastPathComponent()
    r.record("absoluteString", v.absoluteString)
}
