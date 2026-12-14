// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_configuration_background_identifier_variant(_ r: Recorder) {
    let config: URLSessionConfiguration = .background(withIdentifier: "other-probe-session")
    r.record("identifier", config.identifier)
    r.record("cellular", config.allowsCellularAccess)
    r.record("expensive", config.allowsExpensiveNetworkAccess)
    r.record("constrained", config.allowsConstrainedNetworkAccess)
    r.record("ultraConstrained", config.allowsUltraConstrainedNetworkAccess)
    r.record("waits", config.waitsForConnectivity)
    r.record("networkServiceType", config.networkServiceType.rawValue)
    r.record("containerIdentifier", config.sharedContainerIdentifier)
    r.record("classicLoading", config.usesClassicLoadingMode)
    r.record("earlyData", config.enablesEarlyData)
    r.record("dnssec", config.requiresDNSSECValidation)
    r.record("shouldSetCookies", config.httpShouldSetCookies)
    r.record("cookieAcceptPolicy", config.httpCookieAcceptPolicy.rawValue)
    r.record("maximumConnections", config.httpMaximumConnectionsPerHost)
    r.record("requestTimeout", config.timeoutIntervalForRequest)
    r.record("resourceTimeout", config.timeoutIntervalForResource)
    r.record("cachePolicy", config.requestCachePolicy.rawValue)
    r.record("discretionary", config.isDiscretionary)
    r.record("launchEvents", config.sessionSendsLaunchEvents)
    r.record("proxyCount", config.connectionProxyDictionary?.count)
    r.record("cachePresent", config.urlCache != nil)
    r.record("sharedCache", config.urlCache === URLCache.shared)
    r.record("cookieStoragePresent", config.httpCookieStorage != nil)
    r.record("sharedCookieStorage", config.httpCookieStorage === HTTPCookieStorage.shared)
    r.record("additionalHeaderCount", config.httpAdditionalHeaders?.count)
    r.record("protocolClasses", config.protocolClasses?.map { NSStringFromClass($0) })
}
