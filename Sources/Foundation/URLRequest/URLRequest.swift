// SPDX-License-Identifier: Apache-2.0

import ObjectiveC
import FoundationEssentials

public struct URLRequest: ReferenceConvertible, Hashable, Sendable {
    public typealias ReferenceType = NSURLRequest
    public typealias CachePolicy = NSURLRequest.CachePolicy
    public typealias NetworkServiceType = NSURLRequest.NetworkServiceType
    public typealias Attribution = NSURLRequest.Attribution

    private var state: RequestState

    /// The timeout the app gave this request, if it gave one.
    internal var explicitTimeout: TimeInterval? { state.hasExplicitTimeout ? state.timeoutInterval : nil }

    internal init(state: RequestState) {
        self.state = state
    }

    internal func protocolProperty(forKey key: String) -> Any? {
        state.protocolProperties[key]
    }

    internal mutating func disableHTTPPipelining() {
        if state.httpShouldUsePipelining {
            state.httpShouldUsePipelining = false
        }
    }

    public init(url: URL, cachePolicy: CachePolicy = .useProtocolCachePolicy, timeoutInterval: TimeInterval = 60) {
        state = RequestState(url: url, cachePolicy: cachePolicy, timeoutInterval: timeoutInterval)
    }

    public var url: URL? {
        get { state.url }
        set { state.url = newValue }
    }

    public var cachePolicy: NSURLRequest.CachePolicy {
        get { state.cachePolicy }
        set { state.cachePolicy = newValue }
    }

    public var timeoutInterval: TimeInterval {
        get { state.timeoutInterval }
        set { state.timeoutInterval = newValue }
    }

    public var mainDocumentURL: URL? {
        get { state.mainDocumentURL }
        set { state.mainDocumentURL = newValue }
    }

    public var networkServiceType: NSURLRequest.NetworkServiceType {
        get { state.networkServiceType }
        set { state.networkServiceType = newValue }
    }

    public var allowsCellularAccess: Bool {
        get { state.allowsCellularAccess }
        set { state.allowsCellularAccess = newValue }
    }

    public var allowsExpensiveNetworkAccess: Bool {
        get { state.allowsExpensiveNetworkAccess }
        set { state.allowsExpensiveNetworkAccess = newValue }
    }

    public var allowsConstrainedNetworkAccess: Bool {
        get { state.allowsConstrainedNetworkAccess }
        set { state.allowsConstrainedNetworkAccess = newValue }
    }

    @available(iOS 26.1, macOS 26.1, *)
    public var allowsUltraConstrainedNetworkAccess: Bool {
        get { state.allowsUltraConstrainedNetworkAccess }
        set { state.allowsUltraConstrainedNetworkAccess = newValue }
    }

    public var assumesHTTP3Capable: Bool {
        get { state.assumesHTTP3Capable }
        set { state.assumesHTTP3Capable = newValue }
    }

    public var requiresDNSSECValidation: Bool {
        get { state.requiresDNSSECValidation }
        set { state.requiresDNSSECValidation = newValue }
    }

    public var allowsPersistentDNS: Bool {
        get { state.allowsPersistentDNS }
        set { state.allowsPersistentDNS = newValue }
    }

    public var cookiePartitionIdentifier: String? {
        get { state.cookiePartitionIdentifier }
        set { state.cookiePartitionIdentifier = newValue }
    }

    public var attribution: NSURLRequest.Attribution {
        get { state.attribution }
        set { state.attribution = newValue }
    }

    public var allHTTPHeaderFields: [String : String]? {
        get { state.allHTTPHeaderFields }
        set { state.mergeHeaders(newValue) }
    }

    public var httpBody: Data? {
        get { state.httpBody }
        set { state.setBody(newValue) }
    }

    public var httpBodyStream: InputStream? {
        get { state.httpBodyStream }
        set { state.setBodyStream(newValue) }
    }

    public var httpShouldHandleCookies: Bool {
        get { state.httpShouldHandleCookies }
        set { state.httpShouldHandleCookies = newValue }
    }

    @available(*, deprecated, message: "HTTP/1.1 pipelining; HTTP/2 and later ignore it")
    public var httpShouldUsePipelining: Bool {
        get { state.httpShouldUsePipelining }
        set { state.httpShouldUsePipelining = newValue }
    }

    public var httpMethod: String? {
        get { state.httpMethod }
        set { state.setHTTPMethod(newValue) }
    }

    public func value(forHTTPHeaderField field: String) -> String? {
        state.value(for: field)
    }

    public mutating func setValue(_ value: String?, forHTTPHeaderField field: String) {
        state.setHeader(value, for: field)
    }

    public mutating func addValue(_ value: String, forHTTPHeaderField field: String) {
        state.addHeader(value, for: field)
    }

    public func hash(into hasher: inout Hasher) {
        state.hash(into: &hasher)
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.state.matches(rhs.state)
    }
}

extension URLRequest: CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {
    public var description: String { url?.description ?? "url: nil" }
    public var debugDescription: String { description }

    public var customMirror: Mirror {
        Mirror(self, children: [
            "url": url as Any,
            "cachePolicy": cachePolicy.rawValue,
            "timeoutInterval": timeoutInterval,
            "mainDocumentURL": mainDocumentURL as Any,
            "networkServiceType": networkServiceType,
            "allowsCellularAccess": allowsCellularAccess,
            "httpMethod": httpMethod as Any,
            "allHTTPHeaderFields": allHTTPHeaderFields as Any,
            "httpBody": httpBody as Any,
            "httpBodyStream": httpBodyStream as Any,
            "httpShouldHandleCookies": httpShouldHandleCookies,
        ], displayStyle: .struct)
    }
}

extension URLRequest: _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSURLRequest {
        NSMutableURLRequest(__requestState: RequestStorage(state))
    }

    public static func _forceBridgeFromObjectiveC(_ source: NSURLRequest, result: inout URLRequest?) {
        result = URLRequest(state: source.mutableRequestState)
    }

    public static func _conditionallyBridgeFromObjectiveC(_ source: NSURLRequest, result: inout URLRequest?) -> Bool {
        _forceBridgeFromObjectiveC(source, result: &result)
        return true
    }

    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSURLRequest?) -> URLRequest {
        URLRequest(state: source!.mutableRequestState)
    }
}
