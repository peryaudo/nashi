// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class AlternateAttributeProbeProtocol: URLProtocol {}

private final class AlternateAttributeProbeClient: NSObject, URLProtocolClient, @unchecked Sendable {
    private let lock = NSLock()
    private var calls: [String] = []

    var callbacks: [String] {
        lock.lock()
        defer { lock.unlock() }
        return calls
    }

    private func append(_ name: String) {
        lock.lock()
        defer { lock.unlock() }
        calls.append(name)
    }

    func urlProtocol(_ sender: URLProtocol, didReceive response: URLResponse, cacheStoragePolicy policy: URLCache.StoragePolicy) {
        append("response")
    }

    func urlProtocol(_ sender: URLProtocol, wasRedirectedTo request: URLRequest, redirectResponse: URLResponse) {
        append("redirect")
    }

    func urlProtocol(_ sender: URLProtocol, cachedResponseIsValid cachedResponse: CachedURLResponse) {
        append("validCache")
    }

    func urlProtocol(_ sender: URLProtocol, didCancel challenge: URLAuthenticationChallenge) {
        append("cancelChallenge")
    }

    func urlProtocol(_ sender: URLProtocol, didReceive challenge: URLAuthenticationChallenge) {
        append("challenge")
    }

    func urlProtocol(_ sender: URLProtocol, didFailWithError error: any Error) {
        append("failure")
    }

    func urlProtocol(_ sender: URLProtocol, didLoad data: Data) {
        append("data")
    }

    func urlProtocolDidFinishLoading(_ sender: URLProtocol) {
        append("finish")
    }
}

func probe_Foundation_URLProtocol_init_attributes_alternate(_ r: Recorder) {
    var request = URLRequest(url: URL(string: "nashi-test://other.invalid/source")!)
    request.httpMethod = "POST"
    request.setValue("other", forHTTPHeaderField: "X-Probe")
    let client = AlternateAttributeProbeClient()
    let instance = AlternateAttributeProbeProtocol(request: request, cachedResponse: nil, client: client)

    r.record("requestEqual", instance.request == request)
    r.record("url", instance.request.url?.absoluteString)
    r.record("method", instance.request.httpMethod)
    r.record("headers", instance.request.allHTTPHeaderFields)
    r.record("sameClient", instance.client === client)
    r.record("hasClient", instance.client != nil)
    r.record("hasCachedResponse", instance.cachedResponse != nil)
    r.record("hasTask", instance.task != nil)
}
