// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class CanonicalDispatchAlternateProbeProtocol: URLProtocol {
    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        var canonical = request
        canonical.setValue("canonical", forHTTPHeaderField: "X-Probe")
        return canonical
    }
}

func probe_Foundation_URLProtocol_canonical_override_alternate(_ r: Recorder) {
    let kind: URLProtocol.Type = CanonicalDispatchAlternateProbeProtocol.self
    var request = URLRequest(url: URL(string: "https://other.invalid/alternate")!)
    request.setValue("incoming", forHTTPHeaderField: "X-Probe")
    let canonical = kind.canonicalRequest(for: request)
    r.record("incoming", request.value(forHTTPHeaderField: "X-Probe"))
    r.record("canonical", canonical.value(forHTTPHeaderField: "X-Probe"))
    r.record("idempotent", kind.canonicalRequest(for: canonical) == canonical)
}
