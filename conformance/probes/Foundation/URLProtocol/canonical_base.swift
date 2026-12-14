// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLProtocol_canonical_base(_ r: Recorder) {
    var request = URLRequest(url: URL(string: "https://example.invalid/resource")!)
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
    let canonical = URLProtocol.canonicalRequest(for: request)
    r.record("equal", canonical == request)
    r.record("url", canonical.url?.absoluteString)
    r.record("method", canonical.httpMethod)
    var headers = canonical.allHTTPHeaderFields
    var leadingTagMatchesPreferredLanguage = false
    if let key = headers?.keys.first(where: { $0.caseInsensitiveCompare("Accept-Language") == .orderedSame }),
       let value = headers?[key],
       let preferred = Locale.preferredLanguages.first {
        let end = value.firstIndex(of: ",") ?? value.endIndex
        leadingTagMatchesPreferredLanguage = value[..<end] == preferred
        if leadingTagMatchesPreferredLanguage {
            headers?[key] = "<preferred language>" + value[end...]
        }
    }
    r.record("headers", headers)
    r.record("leadingTagMatchesPreferredLanguage", leadingTagMatchesPreferredLanguage)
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
