// SPDX-License-Identifier: Apache-2.0
// The URLCache overloads that take a URLSessionDataTask (area Foundation/URLCache,
// docs/spec/Foundation/URLCache.md; their task semantics are in docs/spec/Foundation/URLSession.md).

import ObjectiveC
import FoundationEssentials
import Dispatch

extension URLCache {
    private func cacheRequest(for task: URLSessionDataTask) -> URLRequest? {
        task.currentRequest
    }

    @objc open func storeCachedResponse(_ cachedResponse: CachedURLResponse, for dataTask: URLSessionDataTask) {
        guard let request = cacheRequest(for: dataTask) else { return }
        let scheme = request.url?.scheme?.lowercased()
        guard scheme == "http" || scheme == "https" || cachedResponse.response is HTTPURLResponse else { return }
        storeCachedResponse(cachedResponse, for: request)
    }

    @objc open func getCachedResponse(for dataTask: URLSessionDataTask,
                                      completionHandler: @escaping @Sendable (CachedURLResponse?) -> Void) {
        let request = cacheRequest(for: dataTask)
        DispatchQueue.global().async { completionHandler(request.flatMap { self.cachedResponse(for: $0) }) }
    }

    public func cachedResponse(for dataTask: URLSessionDataTask) async -> CachedURLResponse? {
        await withCheckedContinuation { continuation in
            getCachedResponse(for: dataTask) { continuation.resume(returning: $0) }
        }
    }

    @objc open func removeCachedResponse(for dataTask: URLSessionDataTask) {
        if let request = cacheRequest(for: dataTask) { removeCachedResponse(for: request) }
    }
}
