// SPDX-License-Identifier: Apache-2.0
import Dispatch
import Foundation
import ProbeKit

func probe_Foundation_URLSession_task_cache_store_response_type(_ r: Recorder) {
    let cache = URLCache(memoryCapacity: 65536, diskCapacity: 0, diskPath: nil)
    let configuration = URLSessionConfiguration.ephemeral
    configuration.urlCache = cache
    let session = URLSession(configuration: configuration)
    defer { session.invalidateAndCancel() }
    let url = URL(string: "http://session-review.invalid/cache")!
    let request = URLRequest(url: url)
    let task = session.dataTask(with: request)
    let plain = URLResponse(url: url, mimeType: "text/plain", expectedContentLength: 6, textEncodingName: nil)
    let http = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                               headerFields: ["Content-Type": "text/plain", "Content-Length": "6"])!
    let payload = Data("stored".utf8)
    let done = DispatchSemaphore(value: 0)
    Task.detached {
        defer { done.signal() }
        r.record("taskState", task.state.rawValue)
        let plainEntry = CachedURLResponse(response: plain, data: payload, userInfo: nil, storagePolicy: .allowedInMemoryOnly)
        cache.storeCachedResponse(plainEntry, for: task)
        await recordLookups("plain", cache, request, task, r)

        cache.removeAllCachedResponses()
        let httpEntry = CachedURLResponse(response: http, data: payload, userInfo: nil, storagePolicy: .allowedInMemoryOnly)
        cache.storeCachedResponse(httpEntry, for: task)
        await recordLookups("http", cache, request, task, r)
    }
    precondition(done.wait(timeout: .now() + .milliseconds(500)) == .success, "Cache lookups did not complete")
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
