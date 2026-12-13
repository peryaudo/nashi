// SPDX-License-Identifier: Apache-2.0
// The URL request structure, declared from https://developer.apple.com/documentation/foundation/urlrequest
// and its member pages (docs/spec/Foundation/URLRequest.md, "Declarations"). httpBodyStream is not
// declared: the target has no InputStream.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public struct URLRequest: ReferenceConvertible, Equatable, Hashable, Sendable {
    public typealias ReferenceType = NSURLRequest
    public typealias CachePolicy = NSURLRequest.CachePolicy
    public typealias NetworkServiceType = NSURLRequest.NetworkServiceType
    public typealias Attribution = NSURLRequest.Attribution

    public init(url: URL, cachePolicy: URLRequest.CachePolicy = .useProtocolCachePolicy, timeoutInterval: TimeInterval = 60.0) {
        nashiUnimplemented("URLRequest.init(url:cachePolicy:timeoutInterval:)")
    }

    public var url: URL? {
        get {
            nashiUnimplemented("URLRequest.url")
        }
        set {
            nashiUnimplemented("URLRequest.url")
        }
    }

    public var cachePolicy: URLRequest.CachePolicy {
        get {
            nashiUnimplemented("URLRequest.cachePolicy")
        }
        set {
            nashiUnimplemented("URLRequest.cachePolicy")
        }
    }

    public var timeoutInterval: TimeInterval {
        get {
            nashiUnimplemented("URLRequest.timeoutInterval")
        }
        set {
            nashiUnimplemented("URLRequest.timeoutInterval")
        }
    }

    public var mainDocumentURL: URL? {
        get {
            nashiUnimplemented("URLRequest.mainDocumentURL")
        }
        set {
            nashiUnimplemented("URLRequest.mainDocumentURL")
        }
    }

    public var networkServiceType: URLRequest.NetworkServiceType {
        get {
            nashiUnimplemented("URLRequest.networkServiceType")
        }
        set {
            nashiUnimplemented("URLRequest.networkServiceType")
        }
    }

    public var allowsCellularAccess: Bool {
        get {
            nashiUnimplemented("URLRequest.allowsCellularAccess")
        }
        set {
            nashiUnimplemented("URLRequest.allowsCellularAccess")
        }
    }

    public var allowsExpensiveNetworkAccess: Bool {
        get {
            nashiUnimplemented("URLRequest.allowsExpensiveNetworkAccess")
        }
        set {
            nashiUnimplemented("URLRequest.allowsExpensiveNetworkAccess")
        }
    }

    public var allowsConstrainedNetworkAccess: Bool {
        get {
            nashiUnimplemented("URLRequest.allowsConstrainedNetworkAccess")
        }
        set {
            nashiUnimplemented("URLRequest.allowsConstrainedNetworkAccess")
        }
    }

    @available(iOS 26.1, macOS 26.1, *)
    public var allowsUltraConstrainedNetworkAccess: Bool {
        get {
            nashiUnimplemented("URLRequest.allowsUltraConstrainedNetworkAccess")
        }
        set {
            nashiUnimplemented("URLRequest.allowsUltraConstrainedNetworkAccess")
        }
    }

    public var assumesHTTP3Capable: Bool {
        get {
            nashiUnimplemented("URLRequest.assumesHTTP3Capable")
        }
        set {
            nashiUnimplemented("URLRequest.assumesHTTP3Capable")
        }
    }

    public var requiresDNSSECValidation: Bool {
        get {
            nashiUnimplemented("URLRequest.requiresDNSSECValidation")
        }
        set {
            nashiUnimplemented("URLRequest.requiresDNSSECValidation")
        }
    }

    public var allowsPersistentDNS: Bool {
        get {
            nashiUnimplemented("URLRequest.allowsPersistentDNS")
        }
        set {
            nashiUnimplemented("URLRequest.allowsPersistentDNS")
        }
    }

    public var cookiePartitionIdentifier: String? {
        get {
            nashiUnimplemented("URLRequest.cookiePartitionIdentifier")
        }
        set {
            nashiUnimplemented("URLRequest.cookiePartitionIdentifier")
        }
    }

    public var attribution: URLRequest.Attribution {
        get {
            nashiUnimplemented("URLRequest.attribution")
        }
        set {
            nashiUnimplemented("URLRequest.attribution")
        }
    }

    public var allHTTPHeaderFields: [String : String]? {
        get {
            nashiUnimplemented("URLRequest.allHTTPHeaderFields")
        }
        set {
            nashiUnimplemented("URLRequest.allHTTPHeaderFields")
        }
    }

    public var httpBody: Data? {
        get {
            nashiUnimplemented("URLRequest.httpBody")
        }
        set {
            nashiUnimplemented("URLRequest.httpBody")
        }
    }

    public var httpShouldHandleCookies: Bool {
        get {
            nashiUnimplemented("URLRequest.httpShouldHandleCookies")
        }
        set {
            nashiUnimplemented("URLRequest.httpShouldHandleCookies")
        }
    }

    @available(*, deprecated, message: "HTTP/1.1 pipelining; HTTP/2 and later ignore it")
    public var httpShouldUsePipelining: Bool {
        get {
            nashiUnimplemented("URLRequest.httpShouldUsePipelining")
        }
        set {
            nashiUnimplemented("URLRequest.httpShouldUsePipelining")
        }
    }

    public var httpMethod: String? {
        get {
            nashiUnimplemented("URLRequest.httpMethod")
        }
        set {
            nashiUnimplemented("URLRequest.httpMethod")
        }
    }

    public func value(forHTTPHeaderField field: String) -> String? {
        nashiUnimplemented("URLRequest.value(forHTTPHeaderField:)")
    }

    public mutating func setValue(_ value: String?, forHTTPHeaderField field: String) {
        nashiUnimplemented("URLRequest.setValue(_:forHTTPHeaderField:)")
    }

    public mutating func addValue(_ value: String, forHTTPHeaderField field: String) {
        nashiUnimplemented("URLRequest.addValue(_:forHTTPHeaderField:)")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("URLRequest.hash(into:)")
    }

    public static func == (lhs: URLRequest, rhs: URLRequest) -> Bool {
        nashiUnimplemented("URLRequest.==(_:_:)")
    }
}

extension URLRequest: CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {
    public var description: String {
        nashiUnimplemented("URLRequest.description")
    }

    public var debugDescription: String {
        nashiUnimplemented("URLRequest.debugDescription")
    }

    public var customMirror: Mirror {
        nashiUnimplemented("URLRequest.customMirror")
    }
}

extension URLRequest: _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSURLRequest {
        nashiUnimplemented("URLRequest._bridgeToObjectiveC()")
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSURLRequest, result: inout URLRequest?) {
        nashiUnimplemented("URLRequest._forceBridgeFromObjectiveC(_:result:)")
    }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSURLRequest, result: inout URLRequest?) -> Bool {
        nashiUnimplemented("URLRequest._conditionallyBridgeFromObjectiveC(_:result:)")
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSURLRequest?) -> URLRequest {
        nashiUnimplemented("URLRequest._unconditionallyBridgeFromObjectiveC(_:)")
    }
}
