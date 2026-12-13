// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_mainDocumentURL_set_mut(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = NSMutableURLRequest(url: u)
    q.mainDocumentURL = URL(string: "https://example.com/main")
    r.record("value", q.mainDocumentURL?.absoluteString)
}
