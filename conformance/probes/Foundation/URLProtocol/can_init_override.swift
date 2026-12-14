// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class AdmissionOverrideProbeProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "nashi-test"
    }
}

func probe_Foundation_URLProtocol_can_init_override(_ r: Recorder) {
    let kind: URLProtocol.Type = AdmissionOverrideProbeProtocol.self
    let accepted = URLRequest(url: URL(string: "nashi-test://example.invalid/resource")!)
    let declined = URLRequest(url: URL(string: "https://example.invalid/resource")!)
    r.record("accepted", kind.canInit(with: accepted))
    r.record("declined", kind.canInit(with: declined))
}
