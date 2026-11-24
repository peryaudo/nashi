// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_components_query_kept(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a?q=1#f") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(components: "b", "c")
    r.record("absoluteString", v.absoluteString)
}
