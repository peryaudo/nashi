// SPDX-License-Identifier: Apache-2.0
// Behavior and open questions are recorded in docs/spec/Foundation/URLProtocol.md.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime
internal import Synchronization

@objc(NSURLProtocol)
open class URLProtocol: NSObject {
    private static let registry = Mutex<[URLProtocol.Type]>([])
    private let storedRequest: URLRequest
    private let storedCachedResponse: CachedURLResponse?
    private let storedClient: (any URLProtocolClient)?
    private weak var storedTask: URLSessionTask?

    internal static var registeredClasses: [URLProtocol.Type] {
        registry.withLock { Array($0.reversed()) }
    }

    @objc(initWithRequest:cachedResponse:client:)
    public init(request: URLRequest, cachedResponse: CachedURLResponse?,
                client: (any URLProtocolClient)?) {
        storedRequest = request
        storedCachedResponse = cachedResponse
        storedClient = client
        storedTask = nil
        super.init()
    }

    public convenience init(task: URLSessionTask, cachedResponse: CachedURLResponse?,
                            client: (any URLProtocolClient)?) {
        guard let request = task.currentRequest else {
            preconditionFailure("URLProtocol requires a task with a request")
        }
        self.init(request: request, cachedResponse: cachedResponse, client: client)
        storedTask = task
    }

    internal static func instantiate(for task: URLSessionTask, request: URLRequest,
                                     client: any URLProtocolClient,
                                     cachedResponse: CachedURLResponse?) -> URLProtocol? {
        let selector = #selector(URLProtocol.init(request:cachedResponse:client:))
        let alloc = sel_registerName("alloc")
        guard let allocator = class_getMethodImplementation(object_getClass(self), alloc),
              let initializer = class_getMethodImplementation(self, selector) else { return nil }
        typealias Allocate = @convention(c) (AnyClass, Selector) -> UnsafeMutableRawPointer
        typealias Initialize = @convention(c) (UnsafeMutableRawPointer, Selector, NSURLRequest,
                                               CachedURLResponse?, AnyObject) -> UnsafeMutableRawPointer?
        let allocated = unsafeBitCast(allocator, to: Allocate.self)(self, alloc)
        guard let initialized = unsafeBitCast(initializer, to: Initialize.self)(
            allocated, selector, request._bridgeToObjectiveC(), cachedResponse, client) else { return nil }
        let instance = Unmanaged<URLProtocol>.fromOpaque(initialized).takeRetainedValue()
        instance.storedTask = task
        return instance
    }

    open class func registerClass(_ protocolClass: AnyClass) -> Bool {
        guard let type = protocolClass as? URLProtocol.Type, type != URLProtocol.self else { return false }
        registry.withLock { classes in
            if !classes.contains(where: { $0 == type }) {
                classes.append(type)
            }
        }
        return true
    }

    open class func unregisterClass(_ protocolClass: AnyClass) {
        registry.withLock { $0.removeAll { $0 == protocolClass } }
    }

    open class func canInit(with request: URLRequest) -> Bool {
        preconditionFailure("Subclass must override canInit(with:) for a request")
    }

    open class func canInit(with task: URLSessionTask) -> Bool {
        guard let request = task.currentRequest else { return false }
        return canInit(with: request)
    }

    open class func property(forKey key: String, in request: URLRequest) -> Any? {
        request.protocolProperty(forKey: key)
    }

    open class func setProperty(_ value: Any, forKey key: String, in request: NSMutableURLRequest) {
        request.requestStorage.value.protocolProperties[key] = value as AnyObject
    }

    open class func removeProperty(forKey key: String, in request: NSMutableURLRequest) {
        request.requestStorage.value.protocolProperties[key] = nil
    }

    open class func canonicalRequest(for request: URLRequest) -> URLRequest {
        precondition(self == URLProtocol.self, "Subclass must override canonicalRequest(for:)")
        guard let scheme = request.url?.scheme?.lowercased(), scheme == "http" || scheme == "https"
        else { return request }

        var canonical = request
        canonical.disableHTTPPipelining()
        for (field, value) in [
            ("Accept", "*/*"), ("Accept-Encoding", "gzip, deflate, br"),
        ] where canonical.value(forHTTPHeaderField: field) == nil {
            canonical.setValue(value, forHTTPHeaderField: field)
        }
        if canonical.value(forHTTPHeaderField: "Accept-Language") == nil {
            canonical.setValue(preferredLanguageHeader, forHTTPHeaderField: "Accept-Language")
        }
        return canonical
    }

    private static var preferredLanguageHeader: String? {
        guard let preferred = Locale.preferredLanguages.first,
              let primary = preferred.split(separator: "-").first else { return nil }
        if primary != preferred[...] {
            return "\(preferred),\(primary);q=0.9"
        }
        // U3 records a regional header for the standing bare language preference.
        let locale = Locale.current
        guard locale.language.languageCode?.identifier == preferred,
              let region = locale.region?.identifier else { return preferred }
        return "\(preferred)-\(region),\(preferred);q=0.9"
    }

    open class func requestIsCacheEquivalent(_ a: URLRequest, to b: URLRequest) -> Bool {
        guard let first = a.url, let second = b.url else { return false }
        return cacheURLKey(first) == cacheURLKey(second)
    }

    private static func cacheURLKey(_ url: URL) -> String {
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: true)
        else { return url.absoluteString }
        // Assigning the scheme can re-encode the host.
        let host = components.encodedHost?.lowercased()
        components.scheme = components.scheme?.lowercased()
        components.encodedHost = host
        if components.percentEncodedPath.isEmpty, components.scheme == "http" || components.scheme == "https" {
            components.percentEncodedPath = "/"
        }
        return components.string ?? url.absoluteString
    }

    open func startLoading() {
        preconditionFailure("Subclass must override startLoading()")
    }

    open func stopLoading() {
        preconditionFailure("Subclass must override stopLoading()")
    }

    open var cachedResponse: CachedURLResponse? {
        storedCachedResponse
    }

    open var client: (any URLProtocolClient)? {
        storedClient
    }

    open var request: URLRequest {
        storedRequest
    }

    open var task: URLSessionTask? {
        storedTask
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
