// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class InheritedAdmissionProbeProtocol: URLProtocol {}

func probe_Foundation_URLProtocol_can_init_subclass(_ r: Recorder) {
    let request = URLRequest(url: URL(string: "https://example.invalid/resource")!)
    r.record("canInit", InheritedAdmissionProbeProtocol.canInit(with: request))
}
