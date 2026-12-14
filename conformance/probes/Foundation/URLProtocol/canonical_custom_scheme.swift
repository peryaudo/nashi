// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_canonical_custom_scheme(_ r: Recorder) {
    var request = URLRequest(url: URL(string: "nashi-test://example.invalid/feed")!)
    request.setValue("original", forHTTPHeaderField: "X-Probe")
    request.httpShouldUsePipelining = true

    let canonical = URLProtocol.canonicalRequest(for: request)
    r.record("equal", canonical == request)
    r.record("url", canonical.url?.absoluteString)
    r.record("customHeader", canonical.value(forHTTPHeaderField: "X-Probe"))
    r.record("accept", canonical.value(forHTTPHeaderField: "Accept"))
    r.record("acceptEncoding", canonical.value(forHTTPHeaderField: "Accept-Encoding"))
    r.record("hasAcceptLanguage", canonical.value(forHTTPHeaderField: "Accept-Language") != nil)
    r.record("usesPipelining", canonical.httpShouldUsePipelining)
}
