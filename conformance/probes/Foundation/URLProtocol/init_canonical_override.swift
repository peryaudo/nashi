// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class CanonicalOverrideProbeProtocol: URLProtocol {
    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        var canonical = request
        canonical.url = URL(string: "https://example.invalid/canonical")!
        canonical.httpMethod = "HEAD"
        return canonical
    }
}

func probe_Foundation_URLProtocol_init_canonical_override(_ r: Recorder) {
    let request = URLRequest(url: URL(string: "https://example.invalid/original")!)
    let instance = CanonicalOverrideProbeProtocol(request: request, cachedResponse: nil, client: nil)
    r.record("url", instance.request.url?.absoluteString)
    r.record("method", instance.request.httpMethod)
}
