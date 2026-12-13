// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_mainDocumentURL_independent_of_url(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.url = URL(string: "https://example.org/other")
    r.record("main_nil", q.mainDocumentURL == nil)
}
