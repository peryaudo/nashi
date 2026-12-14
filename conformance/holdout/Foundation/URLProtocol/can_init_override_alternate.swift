// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class AdmissionOverrideAlternateProbeProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "nashi-variant"
    }
}

func probe_Foundation_URLProtocol_can_init_override_alternate(_ r: Recorder) {
    let kind: URLProtocol.Type = AdmissionOverrideAlternateProbeProtocol.self
    let accepted = URLRequest(url: URL(string: "nashi-variant://other.invalid/alternate")!)
    let declined = URLRequest(url: URL(string: "https://other.invalid/alternate")!)
    r.record("accepted", kind.canInit(with: accepted))
    r.record("declined", kind.canInit(with: declined))
}
