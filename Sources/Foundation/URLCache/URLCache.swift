// SPDX-License-Identifier: Apache-2.0
// URLCache, its StoragePolicy and CachedURLResponse, declared from
// https://developer.apple.com/documentation/foundation/urlcache,
// https://developer.apple.com/documentation/foundation/cachedurlresponse and their member pages
// (docs/spec/Foundation/URLCache.md, "What Nashi declares"). The raw values of StoragePolicy are
// open (U1 of the memo). The three members that take a URLSessionDataTask are not declared: the
// target has no URLSessionDataTask (docs/known-gaps.md).

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSURLCache)
open class URLCache: NSObject, @unchecked Sendable {
    open class var shared: URLCache {
        get {
            nashiUnimplemented("URLCache.shared")
        }
        set {
            nashiUnimplemented("URLCache.shared")
        }
    }

    @available(iOS, introduced: 2.0, deprecated: 27.3)
    @available(macOS, introduced: 10.2, deprecated: 27.3)
    @available(tvOS, introduced: 9.0, deprecated: 27.3)
    @available(watchOS, introduced: 2.0, deprecated: 27.3)
    @available(visionOS, introduced: 1.0, deprecated: 27.3)
    public init(memoryCapacity: Int, diskCapacity: Int, diskPath path: String?) {
        nashiUnimplemented("URLCache.init(memoryCapacity:diskCapacity:diskPath:)")
    }

    @available(iOS 13.0, macOS 10.15, tvOS 13.0, watchOS 6.0, *)
    public convenience init(memoryCapacity: Int, diskCapacity: Int, directory: URL? = nil) {
        nashiUnimplemented("URLCache.init(memoryCapacity:diskCapacity:directory:)")
    }

    open func cachedResponse(for request: URLRequest) -> CachedURLResponse? {
        nashiUnimplemented("URLCache.cachedResponse(for:)")
    }

    open func storeCachedResponse(_ cachedResponse: CachedURLResponse, for request: URLRequest) {
        nashiUnimplemented("URLCache.storeCachedResponse(_:for:)")
    }

    open func removeCachedResponse(for request: URLRequest) {
        nashiUnimplemented("URLCache.removeCachedResponse(for:)")
    }

    @available(iOS 8.0, macOS 10.10, *)
    open func removeCachedResponses(since date: Date) {
        nashiUnimplemented("URLCache.removeCachedResponses(since:)")
    }

    open func removeAllCachedResponses() {
        nashiUnimplemented("URLCache.removeAllCachedResponses()")
    }

    open var currentDiskUsage: Int {
        nashiUnimplemented("URLCache.currentDiskUsage")
    }

    open var diskCapacity: Int {
        get {
            nashiUnimplemented("URLCache.diskCapacity")
        }
        set {
            nashiUnimplemented("URLCache.diskCapacity")
        }
    }

    open var currentMemoryUsage: Int {
        nashiUnimplemented("URLCache.currentMemoryUsage")
    }

    open var memoryCapacity: Int {
        get {
            nashiUnimplemented("URLCache.memoryCapacity")
        }
        set {
            nashiUnimplemented("URLCache.memoryCapacity")
        }
    }
}

extension URLCache {
    @objc public enum StoragePolicy: UInt, Sendable, BitwiseCopyable {
        case allowed
        case allowedInMemoryOnly
        case notAllowed
    }
}

@objc(NSCachedURLResponse)
open class CachedURLResponse: NSObject, NSSecureCoding, NSCopying, @unchecked Sendable {
    public init(response: URLResponse, data: Data) {
        nashiUnimplemented("CachedURLResponse.init(response:data:)")
    }

    public init(response: URLResponse, data: Data, userInfo: [AnyHashable: Any]? = nil,
                storagePolicy: URLCache.StoragePolicy) {
        nashiUnimplemented("CachedURLResponse.init(response:data:userInfo:storagePolicy:)")
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("CachedURLResponse.init(coder:)")
    }

    open class var supportsSecureCoding: Bool {
        nashiUnimplemented("CachedURLResponse.supportsSecureCoding")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("CachedURLResponse.encode(with:)")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("CachedURLResponse.copy(with:)")
    }

    open var response: URLResponse {
        nashiUnimplemented("CachedURLResponse.response")
    }

    open var data: Data {
        nashiUnimplemented("CachedURLResponse.data")
    }

    open var userInfo: [AnyHashable: Any]? {
        nashiUnimplemented("CachedURLResponse.userInfo")
    }

    open var storagePolicy: URLCache.StoragePolicy {
        nashiUnimplemented("CachedURLResponse.storagePolicy")
    }
}
