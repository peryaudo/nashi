// SPDX-License-Identifier: Apache-2.0
// Behavior and open questions are recorded in docs/spec/Foundation/URLProtocol.md.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSURLProtocol)
open class URLProtocol: NSObject {
    public init(request: URLRequest, cachedResponse: CachedURLResponse?,
                client: (any URLProtocolClient)?) {
        nashiUnimplemented("URLProtocol.init(request:cachedResponse:client:)")
    }

    public convenience init(task: URLSessionTask, cachedResponse: CachedURLResponse?,
                            client: (any URLProtocolClient)?) {
        nashiUnimplemented("URLProtocol.init(task:cachedResponse:client:)")
    }

    open class func registerClass(_ protocolClass: AnyClass) -> Bool {
        nashiUnimplemented("URLProtocol.registerClass(_:)")
    }

    open class func unregisterClass(_ protocolClass: AnyClass) {
        nashiUnimplemented("URLProtocol.unregisterClass(_:)")
    }

    open class func canInit(with request: URLRequest) -> Bool {
        nashiUnimplemented("URLProtocol.canInit(with:)")
    }

    open class func canInit(with task: URLSessionTask) -> Bool {
        nashiUnimplemented("URLProtocol.canInit(with:)")
    }

    open class func property(forKey key: String, in request: URLRequest) -> Any? {
        nashiUnimplemented("URLProtocol.property(forKey:in:)")
    }

    open class func setProperty(_ value: Any, forKey key: String, in request: NSMutableURLRequest) {
        nashiUnimplemented("URLProtocol.setProperty(_:forKey:in:)")
    }

    open class func removeProperty(forKey key: String, in request: NSMutableURLRequest) {
        nashiUnimplemented("URLProtocol.removeProperty(forKey:in:)")
    }

    open class func canonicalRequest(for request: URLRequest) -> URLRequest {
        nashiUnimplemented("URLProtocol.canonicalRequest(for:)")
    }

    open class func requestIsCacheEquivalent(_ a: URLRequest, to b: URLRequest) -> Bool {
        nashiUnimplemented("URLProtocol.requestIsCacheEquivalent(_:to:)")
    }

    open func startLoading() {
        nashiUnimplemented("URLProtocol.startLoading()")
    }

    open func stopLoading() {
        nashiUnimplemented("URLProtocol.stopLoading()")
    }

    open var cachedResponse: CachedURLResponse? {
        nashiUnimplemented("URLProtocol.cachedResponse")
    }

    open var client: (any URLProtocolClient)? {
        nashiUnimplemented("URLProtocol.client")
    }

    open var request: URLRequest {
        nashiUnimplemented("URLProtocol.request")
    }

    open var task: URLSessionTask? {
        nashiUnimplemented("URLProtocol.task")
    }
}

@objc(NSURLProtocolClient)
public protocol URLProtocolClient: NSObjectProtocol, Sendable {
    func urlProtocol(_ `protocol`: URLProtocol, wasRedirectedTo request: URLRequest,
                     redirectResponse: URLResponse)
    func urlProtocol(_ `protocol`: URLProtocol, cachedResponseIsValid cachedResponse: CachedURLResponse)
    func urlProtocol(_ `protocol`: URLProtocol, didReceive response: URLResponse,
                     cacheStoragePolicy policy: URLCache.StoragePolicy)
    func urlProtocol(_ `protocol`: URLProtocol, didLoad data: Data)
    func urlProtocolDidFinishLoading(_ `protocol`: URLProtocol)
    func urlProtocol(_ `protocol`: URLProtocol, didFailWithError error: any Error)
    func urlProtocol(_ `protocol`: URLProtocol, didReceive challenge: URLAuthenticationChallenge)
    func urlProtocol(_ `protocol`: URLProtocol, didCancel challenge: URLAuthenticationChallenge)
}
