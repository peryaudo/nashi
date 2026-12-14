// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_canonical_explicit_accept_variant(_ r: Recorder) {
    var request = URLRequest(url: URL(string: "http://assets.invalid/document")!)
    request.setValue("text/plain, text/html;q=0.5", forHTTPHeaderField: "Accept")
    let canonical = URLProtocol.canonicalRequest(for: request)
    r.record("accept", canonical.value(forHTTPHeaderField: "Accept"))
}
