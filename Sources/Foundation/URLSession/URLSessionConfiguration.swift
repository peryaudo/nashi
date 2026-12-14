// SPDX-License-Identifier: Apache-2.0
// The declarations of URLSessionConfiguration for the area Foundation/URLSession
// (docs/spec/Foundation/URLSession.md), from
// https://developer.apple.com/documentation/foundation/urlsessionconfiguration and the pages of its members.

import ObjectiveC
import FoundationEssentials

@objc(NSURLSessionConfiguration)
open class URLSessionConfiguration: NSObject, NSCopying, @unchecked Sendable {
    private static let systemProtocols: [AnyClass] = [
        OfflineHTTPProtocol.self, OfflineDataProtocol.self, OfflineFTPProtocol.self,
        OfflineFileProtocol.self, OfflineAboutProtocol.self,
    ]

    open class var `default`: URLSessionConfiguration { URLSessionConfiguration(identifier: nil) }

    open class var ephemeral: URLSessionConfiguration {
        let configuration = URLSessionConfiguration(identifier: nil)
        // URLSession.md U3 records the initial capacities of this private cache.
        configuration.urlCache = URLCache(memoryCapacity: 512_000, diskCapacity: 0)
        configuration.httpCookieStorage = HTTPCookieStorage()
        return configuration
    }

    open class func background(withIdentifier identifier: String) -> URLSessionConfiguration {
        let configuration = URLSessionConfiguration(identifier: identifier)
        configuration.urlCache = nil
        configuration.sessionSendsLaunchEvents = true
        return configuration
    }

    private init(identifier: String?) {
        self.identifier = identifier
        super.init()
    }

    open private(set) var identifier: String?
    open var httpAdditionalHeaders: [AnyHashable: Any]? = nil
    open var networkServiceType: NSURLRequest.NetworkServiceType = .default
    open var allowsCellularAccess: Bool = true
    open var allowsExpensiveNetworkAccess: Bool = true
    open var allowsConstrainedNetworkAccess: Bool = true
    open var allowsUltraConstrainedNetworkAccess: Bool = false
    open var timeoutIntervalForRequest: TimeInterval = 60
    open var timeoutIntervalForResource: TimeInterval = 7 * 24 * 60 * 60
    open var sharedContainerIdentifier: String? = nil
    open var waitsForConnectivity: Bool = false
    open var usesClassicLoadingMode: Bool = true
    open var enablesEarlyData: Bool = false
    open var requiresDNSSECValidation: Bool = false
    open var httpCookieAcceptPolicy: HTTPCookie.AcceptPolicy = .onlyFromMainDocumentDomain
    open var httpShouldSetCookies: Bool = true
    open var httpCookieStorage: HTTPCookieStorage? = .shared
    open var urlCache: URLCache? = .shared
    open var requestCachePolicy: NSURLRequest.CachePolicy = .useProtocolCachePolicy
    open var sessionSendsLaunchEvents: Bool = false
    open var isDiscretionary: Bool = false
    open var protocolClasses: [AnyClass]? = URLSessionConfiguration.systemProtocols
    open var httpMaximumConnectionsPerHost: Int = 6
    open var connectionProxyDictionary: [AnyHashable: Any]? = nil

    open func copy(with zone: NSZone? = nil) -> Any {
        let copy = URLSessionConfiguration(identifier: identifier)
        copy.httpAdditionalHeaders = httpAdditionalHeaders
        copy.networkServiceType = networkServiceType
        copy.allowsCellularAccess = allowsCellularAccess
        copy.allowsExpensiveNetworkAccess = allowsExpensiveNetworkAccess
        copy.allowsConstrainedNetworkAccess = allowsConstrainedNetworkAccess
        copy.allowsUltraConstrainedNetworkAccess = allowsUltraConstrainedNetworkAccess
        copy.timeoutIntervalForRequest = timeoutIntervalForRequest
        copy.timeoutIntervalForResource = timeoutIntervalForResource
        copy.sharedContainerIdentifier = sharedContainerIdentifier
        copy.waitsForConnectivity = waitsForConnectivity
        copy.usesClassicLoadingMode = usesClassicLoadingMode
        copy.enablesEarlyData = enablesEarlyData
        copy.requiresDNSSECValidation = requiresDNSSECValidation
        copy.httpCookieAcceptPolicy = httpCookieAcceptPolicy
        copy.httpShouldSetCookies = httpShouldSetCookies
        copy.httpCookieStorage = httpCookieStorage
        copy.urlCache = urlCache
        copy.requestCachePolicy = requestCachePolicy
        copy.sessionSendsLaunchEvents = sessionSendsLaunchEvents
        copy.isDiscretionary = isDiscretionary
        copy.protocolClasses = protocolClasses
        copy.httpMaximumConnectionsPerHost = httpMaximumConnectionsPerHost
        copy.connectionProxyDictionary = connectionProxyDictionary
        return copy
    }
}

// U4 records these runtime identities in the configuration. Offline loading uses custom protocols.
@objc(_NSURLHTTPProtocol) private final class OfflineHTTPProtocol: NSObject {}
@objc(_NSURLDataProtocol) private final class OfflineDataProtocol: NSObject {}
@objc(_NSURLFTPProtocol) private final class OfflineFTPProtocol: NSObject {}
@objc(_NSURLFileProtocol) private final class OfflineFileProtocol: NSObject {}
@objc(NSAboutURLProtocol) private final class OfflineAboutProtocol: NSObject {}
