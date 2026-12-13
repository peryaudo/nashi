// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_mainDocumentURL_set_other_mut(_ r: Recorder) {
    let u = URL(string: "http://example.org/x/y?q=1")!
    let q = NSMutableURLRequest(url: u)
    q.mainDocumentURL = URL(string: "http://example.net/m?x=1")
    r.record("value", q.mainDocumentURL?.absoluteString)
}
