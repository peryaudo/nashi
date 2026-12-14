// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class NilClientProbeProtocol: URLProtocol {}

func probe_Foundation_URLProtocol_init_nil_client(_ r: Recorder) {
    let request = URLRequest(url: URL(string: "https://example.invalid/no-client")!)
    let instance = NilClientProbeProtocol(request: request, cachedResponse: nil, client: nil)
    r.record("hasClient", instance.client != nil)
}
