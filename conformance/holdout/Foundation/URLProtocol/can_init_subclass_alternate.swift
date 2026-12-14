// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class InheritedAdmissionAlternateProbeProtocol: URLProtocol {}

func probe_Foundation_URLProtocol_can_init_subclass_alternate(_ r: Recorder) {
    let request = URLRequest(url: URL(string: "nashi-test://example.invalid/alternate")!)
    r.record("canInit", InheritedAdmissionAlternateProbeProtocol.canInit(with: request))
}
