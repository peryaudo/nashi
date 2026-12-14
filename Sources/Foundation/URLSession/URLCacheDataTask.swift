// SPDX-License-Identifier: Apache-2.0
// The URLCache overloads that take a URLSessionDataTask (area Foundation/URLCache,
// docs/spec/Foundation/URLCache.md; their task semantics are in docs/spec/Foundation/URLSession.md).

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension URLCache {
    @objc open func storeCachedResponse(_ cachedResponse: CachedURLResponse, for dataTask: URLSessionDataTask) {
        nashiUnimplemented("URLCache.storeCachedResponse(_:for:)")
    }

    @objc open func getCachedResponse(for dataTask: URLSessionDataTask,
                                      completionHandler: @escaping @Sendable (CachedURLResponse?) -> Void) {
        nashiUnimplemented("URLCache.getCachedResponse(for:completionHandler:)")
    }

    public func cachedResponse(for dataTask: URLSessionDataTask) async -> CachedURLResponse? {
        nashiUnimplemented("URLCache.cachedResponse(for:)")
    }

    @objc open func removeCachedResponse(for dataTask: URLSessionDataTask) {
        nashiUnimplemented("URLCache.removeCachedResponse(for:)")
    }
}
