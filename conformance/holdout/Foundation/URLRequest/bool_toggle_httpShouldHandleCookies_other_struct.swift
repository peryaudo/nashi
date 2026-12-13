// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_bool_toggle_httpShouldHandleCookies_other_struct(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    var q = URLRequest(url: u)
    q.httpShouldHandleCookies = !q.httpShouldHandleCookies
    q.httpShouldHandleCookies = !q.httpShouldHandleCookies
    r.record("value", q.httpShouldHandleCookies)
}
