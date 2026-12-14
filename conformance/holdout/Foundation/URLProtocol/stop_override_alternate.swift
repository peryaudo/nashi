// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class StopDispatchAlternateProbeProtocol: URLProtocol {
    private(set) var invoked = false

    override func stopLoading() {
        invoked = true
    }
}

func probe_Foundation_URLProtocol_stop_override_alternate(_ r: Recorder) {
    let request = URLRequest(url: URL(string: "https://other.invalid/alternate")!)
    let instance = StopDispatchAlternateProbeProtocol(request: request, cachedResponse: nil, client: nil)
    let receiver: URLProtocol = instance
    r.record("before", instance.invoked)
    receiver.stopLoading()
    r.record("after", instance.invoked)
}
