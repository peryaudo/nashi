// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_appending_component_query_and_fragment_kept(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b?q=1#f") else {
        r.record("parsed", false)
        return
    }
    let v = u.appending(component: "c")
    r.record("absoluteString", v.absoluteString)
}
