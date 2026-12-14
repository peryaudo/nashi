// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

private final class Fixture_task_cache_custom_scheme_completed: URLProtocol, @unchecked Sendable {
    static let started = DispatchSemaphore(value: 0)

    override class func canInit(with request: URLRequest) -> Bool {
        guard let url = request.url else { return false }
        return url.host == "session-review.invalid" && (url.scheme == "nashi-review" || url.scheme == "http")
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, let client else { return }
        if url.path == "/stall" {
            Self.started.signal()
            return
        }
        if url.path == "/failure" {
            client.urlProtocol(self, didFailWithError: NSError(domain: "SessionReviewError", code: 72))
            return
        }
        let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                       headerFields: ["Content-Length": "3"])!
        client.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client.urlProtocol(self, didLoad: Data([1, 2, 3]))
        client.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}

private func sessionConfiguration() -> URLSessionConfiguration {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.urlCache = nil
    configuration.protocolClasses = [Fixture_task_cache_custom_scheme_completed.self]
    return configuration
}

private func awaitSignal(_ signal: DispatchSemaphore) {
    precondition(signal.wait(timeout: .now() + .milliseconds(280)) == .success, "Fixture callback did not arrive")
}

func probe_Foundation_URLSession_task_cache_custom_scheme_completed(_ r: Recorder) {
    let cache = URLCache(memoryCapacity: 65536, diskCapacity: 0, diskPath: nil)
    let session = URLSession(configuration: sessionConfiguration())
    defer { session.invalidateAndCancel() }
    let url = URL(string: "nashi-review://session-review.invalid/cache")!
    let request = URLRequest(url: url)
    let completed = DispatchSemaphore(value: 0)
    let task = session.dataTask(with: request) { _, _, error in
        r.record("transferError", error.map { ($0 as NSError).code })
        completed.signal()
    }

    task.resume()
    awaitSignal(completed)
    let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: nil)!
    let cached = CachedURLResponse(response: response, data: Data("stored".utf8), userInfo: nil, storagePolicy: .allowedInMemoryOnly)
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        defer { done.signal() }
        r.record("taskState", task.state.rawValue)
        cache.storeCachedResponse(cached, for: task)
        await recordLookups("afterStore", cache, request, task, r)
        cache.removeCachedResponse(for: task)
        await recordLookups("afterRemove", cache, request, task, r)
    }
    awaitSignal(done)
}

private func recordLookups(_ phase: String, _ cache: URLCache, _ request: URLRequest,
                           _ task: URLSessionDataTask, _ r: Recorder) async {
    let requestResult = cache.cachedResponse(for: request)
    let asyncResult = await cache.cachedResponse(for: task)
    let callbackBody: String? = await withCheckedContinuation { continuation in
        cache.getCachedResponse(for: task) { result in
            continuation.resume(returning: result.map { String(decoding: $0.data, as: UTF8.self) })
        }
    }
    r.record(phase + "Request", requestResult.map { String(decoding: $0.data, as: UTF8.self) })
    r.record(phase + "Async", asyncResult.map { String(decoding: $0.data, as: UTF8.self) })
    r.record(phase + "Callback", callbackBody)
}
