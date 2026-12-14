// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class RequestMutationProbeProtocol: URLProtocol {}

func probe_Foundation_URLProtocol_init_request_mutation(_ r: Recorder) {
    var request = URLRequest(url: URL(string: "https://example.invalid/original")!)
    request.setValue("original", forHTTPHeaderField: "X-Probe")
    let instance = RequestMutationProbeProtocol(request: request, cachedResponse: nil, client: nil)
    request.url = URL(string: "https://example.invalid/changed")!
    request.setValue("changed", forHTTPHeaderField: "X-Probe")
    r.record("protocolURL", instance.request.url?.absoluteString)
    r.record("protocolHeader", instance.request.value(forHTTPHeaderField: "X-Probe"))
    r.record("inputURL", request.url?.absoluteString)
    r.record("inputHeader", request.value(forHTTPHeaderField: "X-Probe"))
}
