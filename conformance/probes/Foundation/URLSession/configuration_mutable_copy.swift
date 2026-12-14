// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLSession_configuration_mutable_copy(_ r: Recorder) {
    let original = URLSessionConfiguration.ephemeral
    original.allowsCellularAccess = false
    original.allowsConstrainedNetworkAccess = false
    original.allowsExpensiveNetworkAccess = false
    original.waitsForConnectivity = true
    original.httpShouldSetCookies = false
    original.httpMaximumConnectionsPerHost = 2
    original.timeoutIntervalForRequest = 11
    original.timeoutIntervalForResource = 23
    original.requestCachePolicy = .reloadIgnoringLocalCacheData
    original.networkServiceType = .background
    original.httpCookieAcceptPolicy = .never
    original.isDiscretionary = true
    original.sessionSendsLaunchEvents = false
    original.connectionProxyDictionary = ["FixtureKey": "value"]
    original.httpAdditionalHeaders = ["X-Copy": "value"]
    original.urlCache = nil
    original.httpCookieStorage = nil
    original.sharedContainerIdentifier = "group.invalid.nashi"
    original.protocolClasses = []

    let copy = original.copy(with: nil) as! URLSessionConfiguration
    r.record("cellular", copy.allowsCellularAccess)
    r.record("constrained", copy.allowsConstrainedNetworkAccess)
    r.record("expensive", copy.allowsExpensiveNetworkAccess)
    r.record("waits", copy.waitsForConnectivity)
    r.record("cookies", copy.httpShouldSetCookies)
    r.record("connections", copy.httpMaximumConnectionsPerHost)
    r.record("requestTimeout", copy.timeoutIntervalForRequest)
    r.record("resourceTimeout", copy.timeoutIntervalForResource)
    r.record("requestCachePolicy", copy.requestCachePolicy.rawValue)
    r.record("networkServiceType", copy.networkServiceType.rawValue)
    r.record("cookiePolicy", copy.httpCookieAcceptPolicy.rawValue)
    r.record("discretionary", copy.isDiscretionary)
    r.record("launchEvents", copy.sessionSendsLaunchEvents)
    r.record("proxy", copy.connectionProxyDictionary?["FixtureKey"] as? String)
    r.record("header", copy.httpAdditionalHeaders?["X-Copy"] as? String)
    r.record("hasCache", copy.urlCache != nil)
    r.record("hasCookieStorage", copy.httpCookieStorage != nil)
    r.record("container", copy.sharedContainerIdentifier)
    r.record("protocolCount", copy.protocolClasses?.count)
}
