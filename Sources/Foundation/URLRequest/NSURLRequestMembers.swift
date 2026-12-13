// SPDX-License-Identifier: Apache-2.0

import ObjectiveC
import FoundationEssentials

extension NSURLRequest {
    internal var requestStorage: RequestStorage { __nashiRequestState() as! RequestStorage }
    internal var requestState: RequestState { requestStorage.value }

    @objc open var url: URL? { requestState.url }

    @objc open var cachePolicy: NSURLRequest.CachePolicy { requestState.cachePolicy }

    @objc open var timeoutInterval: TimeInterval { requestState.timeoutInterval }

    @objc open var mainDocumentURL: URL? { requestState.mainDocumentURL }

    @objc open var networkServiceType: NSURLRequest.NetworkServiceType { requestState.networkServiceType }

    @objc open var allowsCellularAccess: Bool { requestState.allowsCellularAccess }

    @objc open var allowsExpensiveNetworkAccess: Bool { requestState.allowsExpensiveNetworkAccess }

    @objc open var allowsConstrainedNetworkAccess: Bool { requestState.allowsConstrainedNetworkAccess }

    @available(iOS 26.1, macOS 26.1, *)
    @objc open var allowsUltraConstrainedNetworkAccess: Bool { requestState.allowsUltraConstrainedNetworkAccess }

    @objc open var assumesHTTP3Capable: Bool { requestState.assumesHTTP3Capable }

    @objc open var requiresDNSSECValidation: Bool { requestState.requiresDNSSECValidation }

    @objc open var allowsPersistentDNS: Bool { requestState.allowsPersistentDNS }

    @objc open var cookiePartitionIdentifier: String? { requestState.cookiePartitionIdentifier }

    @objc open var attribution: NSURLRequest.Attribution { requestState.attribution }

    @objc open var allHTTPHeaderFields: [String : String]? { requestState.allHTTPHeaderFields }

    @objc open var httpBody: Data? { requestState.httpBody }

    @objc open var httpBodyStream: InputStream? { requestState.httpBodyStream }

    @objc open var httpShouldHandleCookies: Bool { requestState.httpShouldHandleCookies }

    @available(*, deprecated, message: "HTTP/1.1 pipelining; HTTP/2 and later ignore it")
    @objc open var httpShouldUsePipelining: Bool { requestState.httpShouldUsePipelining }

    @objc open func value(forHTTPHeaderField field: String) -> String? {
        requestState.value(for: field)
    }
}

extension NSMutableURLRequest: @unchecked Sendable {
    @objc open override var url: URL? {
        get { super.url }
        set { requestStorage.value.url = newValue }
    }

    @objc open override var cachePolicy: NSURLRequest.CachePolicy {
        get { super.cachePolicy }
        set { requestStorage.value.cachePolicy = newValue }
    }

    @objc open override var timeoutInterval: TimeInterval {
        get { super.timeoutInterval }
        set { requestStorage.value.timeoutInterval = newValue }
    }

    @objc open override var mainDocumentURL: URL? {
        get { super.mainDocumentURL }
        set { requestStorage.value.mainDocumentURL = newValue }
    }

    @objc open override var networkServiceType: NSURLRequest.NetworkServiceType {
        get { super.networkServiceType }
        set { requestStorage.value.networkServiceType = newValue }
    }

    @objc open override var allowsCellularAccess: Bool {
        get { super.allowsCellularAccess }
        set { requestStorage.value.allowsCellularAccess = newValue }
    }

    @objc open override var allowsExpensiveNetworkAccess: Bool {
        get { super.allowsExpensiveNetworkAccess }
        set { requestStorage.value.allowsExpensiveNetworkAccess = newValue }
    }

    @objc open override var allowsConstrainedNetworkAccess: Bool {
        get { super.allowsConstrainedNetworkAccess }
        set { requestStorage.value.allowsConstrainedNetworkAccess = newValue }
    }

    @available(iOS 26.1, macOS 26.1, *)
    @objc open override var allowsUltraConstrainedNetworkAccess: Bool {
        get { super.allowsUltraConstrainedNetworkAccess }
        set { requestStorage.value.allowsUltraConstrainedNetworkAccess = newValue }
    }

    @objc open override var assumesHTTP3Capable: Bool {
        get { super.assumesHTTP3Capable }
        set { requestStorage.value.assumesHTTP3Capable = newValue }
    }

    @objc open override var requiresDNSSECValidation: Bool {
        get { super.requiresDNSSECValidation }
        set { requestStorage.value.requiresDNSSECValidation = newValue }
    }

    @objc open override var allowsPersistentDNS: Bool {
        get { super.allowsPersistentDNS }
        set { requestStorage.value.allowsPersistentDNS = newValue }
    }

    @objc open override var cookiePartitionIdentifier: String? {
        get { super.cookiePartitionIdentifier }
        set { requestStorage.value.cookiePartitionIdentifier = newValue }
    }

    @objc open override var attribution: NSURLRequest.Attribution {
        get { super.attribution }
        set { requestStorage.value.attribution = newValue }
    }

    @objc open override var allHTTPHeaderFields: [String : String]? {
        get { super.allHTTPHeaderFields }
        set { requestStorage.value.mergeHeaders(newValue) }
    }

    @objc open override var httpBody: Data? {
        get { super.httpBody }
        set { requestStorage.value.setBody(newValue) }
    }

    @objc open override var httpBodyStream: InputStream? {
        get { super.httpBodyStream }
        set { requestStorage.value.setBodyStream(newValue) }
    }

    @objc open override var httpShouldHandleCookies: Bool {
        get { super.httpShouldHandleCookies }
        set { requestStorage.value.httpShouldHandleCookies = newValue }
    }

    @available(*, deprecated, message: "HTTP/1.1 pipelining; HTTP/2 and later ignore it")
    @objc open override var httpShouldUsePipelining: Bool {
        get { super.httpShouldUsePipelining }
        set { requestStorage.value.httpShouldUsePipelining = newValue }
    }

    @objc open func setValue(_ value: String?, forHTTPHeaderField field: String) {
        requestStorage.value.setHeader(value, for: field)
    }

    @objc open func addValue(_ value: String, forHTTPHeaderField field: String) {
        requestStorage.value.addHeader(value, for: field)
    }
}

@available(*, deprecated, message: "use a URLRequest variable")
public typealias MutableURLRequest = NSMutableURLRequest

extension NSURLRequest.CachePolicy {
    public static var reloadIgnoringCacheData: Self { .reloadIgnoringLocalCacheData }
}

extension NSURLRequest: _HasCustomAnyHashableRepresentation {
    public func _toCustomAnyHashable() -> AnyHashable? {
        AnyHashable(URLRequest(state: requestState))
    }
}

@_cdecl("_NashiCreateRequestState")
internal func createRequestState(_ url: NSURL?, _ policy: UInt, _ timeout: Double) -> AnyObject {
    RequestStorage(RequestState(url: url?.bridgedValue, cachePolicy: NSURLRequest.CachePolicy(rawValue: policy)!, timeoutInterval: timeout))
}

extension NSURLRequest {
    internal var mutableRequestState: RequestState {
        var state = requestState
        state.archivedRequestMarker = state.archivedRequestMarker ?? (self is NSMutableURLRequest)
        state.archivedBaseFlag = true
        return state
    }
}

@_cdecl("_NashiCopyRequestState")
internal func copyRequestState(_ request: NSURLRequest) -> AnyObject {
    RequestStorage(request.mutableRequestState)
}

@_cdecl("_NashiRequestMethod")
internal func requestMethod(_ request: NSURLRequest) -> NSString {
    request.requestState.httpMethod as NSString
}

@_cdecl("_NashiSetRequestMethod")
internal func setRequestMethod(_ request: NSURLRequest, _ method: NSString?) {
    request.requestStorage.value.setHTTPMethod(method as String?)
}

@_cdecl("_NashiRequestsMatch")
internal func requestsMatch(_ lhs: NSURLRequest, _ rhs: NSURLRequest) -> Bool {
    lhs.requestState.matches(rhs.requestState)
}

@_cdecl("_NashiRequestHash")
internal func requestHash(_ request: NSURLRequest) -> UInt {
    var hasher = Hasher()
    request.requestState.hash(into: &hasher)
    return UInt(bitPattern: hasher.finalize())
}

@_cdecl("_NashiRequestDescription")
internal func requestDescription(_ request: NSURLRequest) -> NSString {
    let name = NSStringFromClass(type(of: request))
    let address = UInt(bitPattern: Unmanaged.passUnretained(request).toOpaque())
    let url = request.url?.description ?? "(null)"
    return "<\(name): 0x\(String(address, radix: 16))> { URL: \(url) }" as NSString
}
