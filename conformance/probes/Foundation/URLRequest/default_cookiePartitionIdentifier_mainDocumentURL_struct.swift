// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_default_cookiePartitionIdentifier_mainDocumentURL_struct(_ r: Recorder) {
    let u = URL(string: "https://example.com/a")!
    let q = URLRequest(url: u)
    r.record("partition", q.cookiePartitionIdentifier)
    r.record("main_document", q.mainDocumentURL?.absoluteString)
}
