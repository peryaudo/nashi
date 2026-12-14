// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class CanonicalDispatchProbeProtocol: URLProtocol {
    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        var canonical = request
        canonical.setValue("normalized", forHTTPHeaderField: "X-Probe")
        return canonical
    }
}

func probe_Foundation_URLProtocol_canonical_override(_ r: Recorder) {
    let kind: URLProtocol.Type = CanonicalDispatchProbeProtocol.self
    var request = URLRequest(url: URL(string: "https://example.invalid/resource")!)
    request.setValue("original", forHTTPHeaderField: "X-Probe")
    let canonical = kind.canonicalRequest(for: request)
    r.record("original", request.value(forHTTPHeaderField: "X-Probe"))
    r.record("canonical", canonical.value(forHTTPHeaderField: "X-Probe"))
    r.record("idempotent", kind.canonicalRequest(for: canonical) == canonical)
}
