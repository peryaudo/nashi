// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_lastPathComponent_query_and_fragment_ignored(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b.txt?x=1.y#z.w") else {
        r.record("parsed", false)
        return
    }
    r.record("value", u.lastPathComponent)
}
