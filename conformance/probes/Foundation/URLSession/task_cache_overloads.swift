// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

import Dispatch

private final class SessionProtocol_task_cache_overloads: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)

    override class func canInit(with request: URLRequest) -> Bool {
        request.url?.scheme == "nashi-session-fixture"
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, let client else { return }
        if url.path == "/stall" {
            Self.started.signal()
            return
        }
        if url.path == "/error" {
            client.urlProtocol(self, didFailWithError: NSError(
                domain: "NashiSessionProbeError", code: 71, userInfo: ["fixture": "protocol"]))
            return
        }
        let body = Data(url.lastPathComponent.utf8)
        var headers = ["Content-Type": "application/octet-stream"]
        if url.path != "/no-length" { headers["Content-Length"] = String(body.count) }
        let response = HTTPURLResponse(url: url, statusCode: 201, httpVersion: "HTTP/1.1", headerFields: headers)!
        client.urlProtocol(self, didReceive: response, cacheStoragePolicy: url.path == "/cache/abc" ? .allowed : .notAllowed)
        if url.path.hasPrefix("/chunks/") {
            for byte in body { client.urlProtocol(self, didLoad: Data([byte])) }
        } else {
            client.urlProtocol(self, didLoad: body)
        }
        client.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

private func fixtureURL(_ path: String) -> URL {
    URL(string: "nashi-session-fixture://fixture.invalid" + path)!
}

private func configuration() -> URLSessionConfiguration {
    let config = URLSessionConfiguration.ephemeral
    config.protocolClasses = [SessionProtocol_task_cache_overloads.self]
    config.urlCache = nil
    return config
}

private func waitFor(_ signal: DispatchSemaphore) {
    precondition(signal.wait(timeout: .now() + .milliseconds(220)) == .success,
                 "URLSession fixture did not reach the expected callback")
}

private func recordError(_ error: (any Error)?, _ r: Recorder, prefix: String = "error") {
    let nsError = error.map { $0 as NSError }
    r.record(prefix + "Domain", nsError?.domain)
    r.record(prefix + "Code", nsError?.code)
    r.record(prefix + "Keys", nsError?.userInfo.keys.sorted())
}

func probe_Foundation_URLSession_task_cache_overloads(_ r: Recorder) {
    let config = configuration()
    let cache = URLCache(memoryCapacity: 4096, diskCapacity: 0, diskPath: nil)
    config.urlCache = cache
    let session = URLSession(configuration: config)
    defer { session.invalidateAndCancel() }
    let url = fixtureURL("/cache-key")
    let request = URLRequest(url: url)
    let task = session.dataTask(with: request)
    let response = URLResponse(url: url, mimeType: "text/plain", expectedContentLength: 3, textEncodingName: nil)
    let cached = CachedURLResponse(response: response, data: Data("abc".utf8), userInfo: nil, storagePolicy: .allowedInMemoryOnly)
    let complete = DispatchSemaphore(value: 0)
    Task.detached {
        defer { complete.signal() }
        cache.storeCachedResponse(cached, for: task)
        let taskLookup = await cache.cachedResponse(for: task)
        r.record("taskLookup", taskLookup.map { String(decoding: $0.data, as: UTF8.self) })
        r.record("requestLookup", cache.cachedResponse(for: request).map { String(decoding: $0.data, as: UTF8.self) })
        let callbackBody: String? = await withCheckedContinuation { continuation in
            cache.getCachedResponse(for: task) { result in
                continuation.resume(returning: result.map { String(decoding: $0.data, as: UTF8.self) })
            }
        }
        r.record("callbackLookup", callbackBody)
        cache.removeCachedResponse(for: task)
        let remaining = await cache.cachedResponse(for: task)
        r.record("remains", remaining != nil)
    }
    waitFor(complete)
}
