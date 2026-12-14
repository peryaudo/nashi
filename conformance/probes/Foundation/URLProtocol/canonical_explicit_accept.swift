// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_canonical_explicit_accept(_ r: Recorder) {
    var request = URLRequest(url: URL(string: "http://example.invalid/feed")!)
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    let canonical = URLProtocol.canonicalRequest(for: request)
    r.record("accept", canonical.value(forHTTPHeaderField: "Accept"))
}
