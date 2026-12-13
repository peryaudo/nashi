// SPDX-License-Identifier: Apache-2.0
// The members of NSURLRequest and NSMutableURLRequest beside the heads in NSURLRequest.h, and the
// three nested enumerations, declared from https://developer.apple.com/documentation/foundation/nsurlrequest,
// https://developer.apple.com/documentation/foundation/nsmutableurlrequest and their member pages
// (docs/spec/Foundation/URLRequest.md, "Declarations"). The raw values of the enumerations are
// open (Q1 to Q3 of the memo). httpBodyStream is not declared: the target has no InputStream.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension NSURLRequest {
    public convenience init(url: URL) {
        nashiUnimplemented("NSURLRequest.init(url:)")
    }

    public convenience init(url: URL, cachePolicy: NSURLRequest.CachePolicy, timeoutInterval: TimeInterval) {
        nashiUnimplemented("NSURLRequest.init(url:cachePolicy:timeoutInterval:)")
    }

    @objc open var url: URL? {
        nashiUnimplemented("NSURLRequest.url")
    }

    @objc open var cachePolicy: NSURLRequest.CachePolicy {
        nashiUnimplemented("NSURLRequest.cachePolicy")
    }

    @objc open var timeoutInterval: TimeInterval {
        nashiUnimplemented("NSURLRequest.timeoutInterval")
    }

    @objc open var mainDocumentURL: URL? {
        nashiUnimplemented("NSURLRequest.mainDocumentURL")
    }

    @objc open var networkServiceType: NSURLRequest.NetworkServiceType {
        nashiUnimplemented("NSURLRequest.networkServiceType")
    }

    @objc open var allowsCellularAccess: Bool {
        nashiUnimplemented("NSURLRequest.allowsCellularAccess")
    }

    @objc open var allowsExpensiveNetworkAccess: Bool {
        nashiUnimplemented("NSURLRequest.allowsExpensiveNetworkAccess")
    }

    @objc open var allowsConstrainedNetworkAccess: Bool {
        nashiUnimplemented("NSURLRequest.allowsConstrainedNetworkAccess")
    }

    @available(iOS 26.1, macOS 26.1, *)
    @objc open var allowsUltraConstrainedNetworkAccess: Bool {
        nashiUnimplemented("NSURLRequest.allowsUltraConstrainedNetworkAccess")
    }

    @objc open var assumesHTTP3Capable: Bool {
        nashiUnimplemented("NSURLRequest.assumesHTTP3Capable")
    }

    @objc open var requiresDNSSECValidation: Bool {
        nashiUnimplemented("NSURLRequest.requiresDNSSECValidation")
    }

    @objc open var allowsPersistentDNS: Bool {
        nashiUnimplemented("NSURLRequest.allowsPersistentDNS")
    }

    @objc open var cookiePartitionIdentifier: String? {
        nashiUnimplemented("NSURLRequest.cookiePartitionIdentifier")
    }

    @objc open var attribution: NSURLRequest.Attribution {
        nashiUnimplemented("NSURLRequest.attribution")
    }

    @objc open var allHTTPHeaderFields: [String : String]? {
        nashiUnimplemented("NSURLRequest.allHTTPHeaderFields")
    }

    @objc open var httpBody: Data? {
        nashiUnimplemented("NSURLRequest.httpBody")
    }

    @objc open var httpShouldHandleCookies: Bool {
        nashiUnimplemented("NSURLRequest.httpShouldHandleCookies")
    }

    @available(*, deprecated, message: "HTTP/1.1 pipelining; HTTP/2 and later ignore it")
    @objc open var httpShouldUsePipelining: Bool {
        nashiUnimplemented("NSURLRequest.httpShouldUsePipelining")
    }

    @objc open func value(forHTTPHeaderField field: String) -> String? {
        nashiUnimplemented("NSURLRequest.value(forHTTPHeaderField:)")
    }
}

extension NSURLRequest: NSSecureCoding {
    @objc public class var supportsSecureCoding: Bool {
        nashiUnimplemented("NSURLRequest.supportsSecureCoding")
    }

    @objc open func encode(with coder: NSCoder) {
        nashiUnimplemented("NSURLRequest.encode(with:)")
    }
}

extension NSMutableURLRequest: @unchecked Sendable {
    @objc open override var url: URL? {
        get {
            nashiUnimplemented("NSMutableURLRequest.url")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.url")
        }
    }

    @objc open override var cachePolicy: NSURLRequest.CachePolicy {
        get {
            nashiUnimplemented("NSMutableURLRequest.cachePolicy")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.cachePolicy")
        }
    }

    @objc open override var timeoutInterval: TimeInterval {
        get {
            nashiUnimplemented("NSMutableURLRequest.timeoutInterval")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.timeoutInterval")
        }
    }

    @objc open override var mainDocumentURL: URL? {
        get {
            nashiUnimplemented("NSMutableURLRequest.mainDocumentURL")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.mainDocumentURL")
        }
    }

    @objc open override var networkServiceType: NSURLRequest.NetworkServiceType {
        get {
            nashiUnimplemented("NSMutableURLRequest.networkServiceType")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.networkServiceType")
        }
    }

    @objc open override var allowsCellularAccess: Bool {
        get {
            nashiUnimplemented("NSMutableURLRequest.allowsCellularAccess")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.allowsCellularAccess")
        }
    }

    @objc open override var allowsExpensiveNetworkAccess: Bool {
        get {
            nashiUnimplemented("NSMutableURLRequest.allowsExpensiveNetworkAccess")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.allowsExpensiveNetworkAccess")
        }
    }

    @objc open override var allowsConstrainedNetworkAccess: Bool {
        get {
            nashiUnimplemented("NSMutableURLRequest.allowsConstrainedNetworkAccess")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.allowsConstrainedNetworkAccess")
        }
    }

    @available(iOS 26.1, macOS 26.1, *)
    @objc open override var allowsUltraConstrainedNetworkAccess: Bool {
        get {
            nashiUnimplemented("NSMutableURLRequest.allowsUltraConstrainedNetworkAccess")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.allowsUltraConstrainedNetworkAccess")
        }
    }

    @objc open override var assumesHTTP3Capable: Bool {
        get {
            nashiUnimplemented("NSMutableURLRequest.assumesHTTP3Capable")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.assumesHTTP3Capable")
        }
    }

    @objc open override var requiresDNSSECValidation: Bool {
        get {
            nashiUnimplemented("NSMutableURLRequest.requiresDNSSECValidation")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.requiresDNSSECValidation")
        }
    }

    @objc open override var allowsPersistentDNS: Bool {
        get {
            nashiUnimplemented("NSMutableURLRequest.allowsPersistentDNS")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.allowsPersistentDNS")
        }
    }

    @objc open override var cookiePartitionIdentifier: String? {
        get {
            nashiUnimplemented("NSMutableURLRequest.cookiePartitionIdentifier")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.cookiePartitionIdentifier")
        }
    }

    @objc open override var attribution: NSURLRequest.Attribution {
        get {
            nashiUnimplemented("NSMutableURLRequest.attribution")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.attribution")
        }
    }

    @objc open override var allHTTPHeaderFields: [String : String]? {
        get {
            nashiUnimplemented("NSMutableURLRequest.allHTTPHeaderFields")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.allHTTPHeaderFields")
        }
    }

    @objc open override var httpBody: Data? {
        get {
            nashiUnimplemented("NSMutableURLRequest.httpBody")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.httpBody")
        }
    }

    @objc open override var httpShouldHandleCookies: Bool {
        get {
            nashiUnimplemented("NSMutableURLRequest.httpShouldHandleCookies")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.httpShouldHandleCookies")
        }
    }

    @available(*, deprecated, message: "HTTP/1.1 pipelining; HTTP/2 and later ignore it")
    @objc open override var httpShouldUsePipelining: Bool {
        get {
            nashiUnimplemented("NSMutableURLRequest.httpShouldUsePipelining")
        }
        set {
            nashiUnimplemented("NSMutableURLRequest.httpShouldUsePipelining")
        }
    }

    @objc open func setValue(_ value: String?, forHTTPHeaderField field: String) {
        nashiUnimplemented("NSMutableURLRequest.setValue(_:forHTTPHeaderField:)")
    }

    @objc open func addValue(_ value: String, forHTTPHeaderField field: String) {
        nashiUnimplemented("NSMutableURLRequest.addValue(_:forHTTPHeaderField:)")
    }
}

@available(*, deprecated, message: "use a URLRequest variable")
public typealias MutableURLRequest = NSMutableURLRequest

extension NSURLRequest {
    @objc public enum CachePolicy: UInt, Sendable, BitwiseCopyable {
        case useProtocolCachePolicy
        case reloadIgnoringLocalCacheData
        case reloadIgnoringLocalAndRemoteCacheData
        case returnCacheDataElseLoad
        case returnCacheDataDontLoad
        case reloadRevalidatingCacheData

        public static var reloadIgnoringCacheData: NSURLRequest.CachePolicy {
            nashiUnimplemented("NSURLRequest.CachePolicy.reloadIgnoringCacheData")
        }
    }

    @objc public enum NetworkServiceType: UInt, Sendable, BitwiseCopyable {
        case `default`
        @available(*, deprecated, message: "use voice")
        case voip
        case video
        case background
        case voice
        case responsiveData
        case avStreaming
        case responsiveAV
        case callSignaling
    }

    @objc public enum Attribution: UInt, Sendable, BitwiseCopyable {
        case developer
        case user
    }
}
