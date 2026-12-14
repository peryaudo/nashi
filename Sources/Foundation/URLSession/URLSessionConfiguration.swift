// SPDX-License-Identifier: Apache-2.0
// The declarations of URLSessionConfiguration for the area Foundation/URLSession
// (docs/spec/Foundation/URLSession.md), from
// https://developer.apple.com/documentation/foundation/urlsessionconfiguration and the pages of its members.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSURLSessionConfiguration)
open class URLSessionConfiguration: NSObject, NSCopying, @unchecked Sendable {
    open class var `default`: URLSessionConfiguration {
        nashiUnimplemented("URLSessionConfiguration.default")
    }

    open class var ephemeral: URLSessionConfiguration {
        nashiUnimplemented("URLSessionConfiguration.ephemeral")
    }

    open class func background(withIdentifier identifier: String) -> URLSessionConfiguration {
        nashiUnimplemented("URLSessionConfiguration.background(withIdentifier:)")
    }

    open var identifier: String? {
        nashiUnimplemented("URLSessionConfiguration.identifier")
    }

    open var httpAdditionalHeaders: [AnyHashable: Any]? {
        get { nashiUnimplemented("URLSessionConfiguration.httpAdditionalHeaders") }
        set { nashiUnimplemented("URLSessionConfiguration.httpAdditionalHeaders") }
    }

    open var networkServiceType: NSURLRequest.NetworkServiceType {
        get { nashiUnimplemented("URLSessionConfiguration.networkServiceType") }
        set { nashiUnimplemented("URLSessionConfiguration.networkServiceType") }
    }

    open var allowsCellularAccess: Bool {
        get { nashiUnimplemented("URLSessionConfiguration.allowsCellularAccess") }
        set { nashiUnimplemented("URLSessionConfiguration.allowsCellularAccess") }
    }

    open var allowsExpensiveNetworkAccess: Bool {
        get { nashiUnimplemented("URLSessionConfiguration.allowsExpensiveNetworkAccess") }
        set { nashiUnimplemented("URLSessionConfiguration.allowsExpensiveNetworkAccess") }
    }

    open var allowsConstrainedNetworkAccess: Bool {
        get { nashiUnimplemented("URLSessionConfiguration.allowsConstrainedNetworkAccess") }
        set { nashiUnimplemented("URLSessionConfiguration.allowsConstrainedNetworkAccess") }
    }

    open var allowsUltraConstrainedNetworkAccess: Bool {
        get { nashiUnimplemented("URLSessionConfiguration.allowsUltraConstrainedNetworkAccess") }
        set { nashiUnimplemented("URLSessionConfiguration.allowsUltraConstrainedNetworkAccess") }
    }

    open var timeoutIntervalForRequest: TimeInterval {
        get { nashiUnimplemented("URLSessionConfiguration.timeoutIntervalForRequest") }
        set { nashiUnimplemented("URLSessionConfiguration.timeoutIntervalForRequest") }
    }

    open var timeoutIntervalForResource: TimeInterval {
        get { nashiUnimplemented("URLSessionConfiguration.timeoutIntervalForResource") }
        set { nashiUnimplemented("URLSessionConfiguration.timeoutIntervalForResource") }
    }

    open var sharedContainerIdentifier: String? {
        get { nashiUnimplemented("URLSessionConfiguration.sharedContainerIdentifier") }
        set { nashiUnimplemented("URLSessionConfiguration.sharedContainerIdentifier") }
    }

    open var waitsForConnectivity: Bool {
        get { nashiUnimplemented("URLSessionConfiguration.waitsForConnectivity") }
        set { nashiUnimplemented("URLSessionConfiguration.waitsForConnectivity") }
    }

    open var usesClassicLoadingMode: Bool {
        get { nashiUnimplemented("URLSessionConfiguration.usesClassicLoadingMode") }
        set { nashiUnimplemented("URLSessionConfiguration.usesClassicLoadingMode") }
    }

    open var enablesEarlyData: Bool {
        get { nashiUnimplemented("URLSessionConfiguration.enablesEarlyData") }
        set { nashiUnimplemented("URLSessionConfiguration.enablesEarlyData") }
    }

    open var requiresDNSSECValidation: Bool {
        get { nashiUnimplemented("URLSessionConfiguration.requiresDNSSECValidation") }
        set { nashiUnimplemented("URLSessionConfiguration.requiresDNSSECValidation") }
    }

    open var httpCookieAcceptPolicy: HTTPCookie.AcceptPolicy {
        get { nashiUnimplemented("URLSessionConfiguration.httpCookieAcceptPolicy") }
        set { nashiUnimplemented("URLSessionConfiguration.httpCookieAcceptPolicy") }
    }

    open var httpShouldSetCookies: Bool {
        get { nashiUnimplemented("URLSessionConfiguration.httpShouldSetCookies") }
        set { nashiUnimplemented("URLSessionConfiguration.httpShouldSetCookies") }
    }

    open var httpCookieStorage: HTTPCookieStorage? {
        get { nashiUnimplemented("URLSessionConfiguration.httpCookieStorage") }
        set { nashiUnimplemented("URLSessionConfiguration.httpCookieStorage") }
    }

    open var urlCache: URLCache? {
        get { nashiUnimplemented("URLSessionConfiguration.urlCache") }
        set { nashiUnimplemented("URLSessionConfiguration.urlCache") }
    }

    open var requestCachePolicy: NSURLRequest.CachePolicy {
        get { nashiUnimplemented("URLSessionConfiguration.requestCachePolicy") }
        set { nashiUnimplemented("URLSessionConfiguration.requestCachePolicy") }
    }

    open var sessionSendsLaunchEvents: Bool {
        get { nashiUnimplemented("URLSessionConfiguration.sessionSendsLaunchEvents") }
        set { nashiUnimplemented("URLSessionConfiguration.sessionSendsLaunchEvents") }
    }

    open var isDiscretionary: Bool {
        get { nashiUnimplemented("URLSessionConfiguration.isDiscretionary") }
        set { nashiUnimplemented("URLSessionConfiguration.isDiscretionary") }
    }

    open var protocolClasses: [AnyClass]? {
        get { nashiUnimplemented("URLSessionConfiguration.protocolClasses") }
        set { nashiUnimplemented("URLSessionConfiguration.protocolClasses") }
    }

    open var httpMaximumConnectionsPerHost: Int {
        get { nashiUnimplemented("URLSessionConfiguration.httpMaximumConnectionsPerHost") }
        set { nashiUnimplemented("URLSessionConfiguration.httpMaximumConnectionsPerHost") }
    }

    open var connectionProxyDictionary: [AnyHashable: Any]? {
        get { nashiUnimplemented("URLSessionConfiguration.connectionProxyDictionary") }
        set { nashiUnimplemented("URLSessionConfiguration.connectionProxyDictionary") }
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("URLSessionConfiguration.copy(with:)")
    }
}
