// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class StartDispatchProbeProtocol: URLProtocol {
    private(set) var invoked = false

    override func startLoading() {
        invoked = true
    }
}

func probe_Foundation_URLProtocol_start_override(_ r: Recorder) {
    let request = URLRequest(url: URL(string: "https://example.invalid/resource")!)
    let instance = StartDispatchProbeProtocol(request: request, cachedResponse: nil, client: nil)
    let receiver: URLProtocol = instance
    r.record("before", instance.invoked)
    receiver.startLoading()
    r.record("after", instance.invoked)
}
