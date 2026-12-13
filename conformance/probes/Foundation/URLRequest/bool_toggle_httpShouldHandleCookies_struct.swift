// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bool_toggle_httpShouldHandleCookies_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    let before = q.httpShouldHandleCookies
    q.httpShouldHandleCookies = !before
    r.record("before", before)
    r.record("after", q.httpShouldHandleCookies)
}
