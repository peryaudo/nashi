// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class InheritedCanonicalAlternateProbeProtocol: URLProtocol {}

func probe_Foundation_URLProtocol_canonical_subclass_alternate(_ r: Recorder) {
    var request = URLRequest(url: URL(string: "nashi-test://example.invalid/alternate")!)
    request.httpMethod = "PATCH"
    request.addValue("payload", forHTTPHeaderField: "X-Probe")
    request.httpBody = Data([3, 1])
    request.cachePolicy = .returnCacheDataElseLoad
    request.timeoutInterval = 17
    request.mainDocumentURL = URL(string: "https://example.invalid/index")
    request.networkServiceType = .background
    request.httpShouldHandleCookies = false
    request.httpShouldUsePipelining = true
    request.allowsCellularAccess = false
    request.allowsExpensiveNetworkAccess = false
    request.allowsConstrainedNetworkAccess = false
    let canonical = InheritedCanonicalAlternateProbeProtocol.canonicalRequest(for: request)
    r.record("equal", canonical == request)
    r.record("url", canonical.url?.absoluteString)
    r.record("method", canonical.httpMethod)
    r.record("headers", canonical.allHTTPHeaderFields)
    r.record("body", canonical.httpBody.map { Array($0) })
    r.record("hasBodyStream", canonical.httpBodyStream != nil)
    r.record("cachePolicy", canonical.cachePolicy.rawValue)
    r.record("timeout", canonical.timeoutInterval)
    r.record("mainDocumentURL", canonical.mainDocumentURL?.absoluteString)
    r.record("networkServiceType", canonical.networkServiceType.rawValue)
    r.record("handlesCookies", canonical.httpShouldHandleCookies)
    r.record("usesPipelining", canonical.httpShouldUsePipelining)
    r.record("allowsCellular", canonical.allowsCellularAccess)
    r.record("allowsExpensive", canonical.allowsExpensiveNetworkAccess)
    r.record("allowsConstrained", canonical.allowsConstrainedNetworkAccess)
}
