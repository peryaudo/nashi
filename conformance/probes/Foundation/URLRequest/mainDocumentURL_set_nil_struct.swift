// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_mainDocumentURL_set_nil_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    var q = URLRequest(url: u)
    q.mainDocumentURL = URL(string: "https://example.com/main")
    q.mainDocumentURL = nil
    r.record("is_nil", q.mainDocumentURL == nil)
}
