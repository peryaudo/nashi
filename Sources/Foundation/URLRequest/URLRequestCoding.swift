// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials

// URLRequest.md U28-U30 describe the observed round trips.
extension NSURLRequest: NSSecureCoding {
    @objc public class var supportsSecureCoding: Bool { true }

    @objc open func encode(with coder: NSCoder) {
        let state = requestState
        coder.encode(coder.requiresSecureCoding, forKey: requestCodingModeKey)
        coder.encode(state.url?.absoluteURL, forKey: "NS.url")
        coder.encode(state.mainDocumentURL, forKey: "NS.mainDocumentURL")
        coder.encode(Int64(bitPattern: UInt64(state.cachePolicy.rawValue)), forKey: "NS.cachePolicy")
        coder.encode(state.timeoutInterval, forKey: "NS.timeoutInterval")
        coder.encode(Int64(bitPattern: UInt64(state.networkServiceType.rawValue)), forKey: "NS.networkServiceType")
        coder.encode(Int64(bitPattern: UInt64(state.attribution.rawValue)), forKey: "NS.attribution")
        coder.encode(state.cookiePartitionIdentifier, forKey: "NS.cookiePartitionIdentifier")
        coder.encode(state.httpMethod, forKey: "NS.httpMethod")
        coder.encode(state.allHTTPHeaderFields, forKey: "NS.allHTTPHeaderFields")
        coder.encode(state.httpBody, forKey: "NS.httpBody")
        for (key, property) in requestCodingFlags {
            coder.encode(state[keyPath: property], forKey: key)
        }
    }
}

private let requestCodingModeKey = "Nashi.requestRequiresSecureCoding"

private let requestCodingFlags: [(String, WritableKeyPath<RequestState, Bool>)] = [
    ("NS.allowsCellularAccess", \.allowsCellularAccess),
    ("NS.allowsExpensiveNetworkAccess", \.allowsExpensiveNetworkAccess),
    ("NS.allowsConstrainedNetworkAccess", \.allowsConstrainedNetworkAccess),
    ("NS.allowsUltraConstrainedNetworkAccess", \.allowsUltraConstrainedNetworkAccess),
    ("NS.assumesHTTP3Capable", \.assumesHTTP3Capable),
    ("NS.requiresDNSSECValidation", \.requiresDNSSECValidation),
    ("NS.allowsPersistentDNS", \.allowsPersistentDNS),
    ("NS.httpShouldHandleCookies", \.httpShouldHandleCookies),
]

@_cdecl("_NashiDecodeRequestState")
internal func decodeRequestState(_ coder: NSCoder) -> AnyObject? {
    // URLRequest.md U32. A keyed request archive is read in its writer's coding mode.
    if let reader = coder as? NSKeyedUnarchiver, reader.containsValue(forKey: requestCodingModeKey) {
        let writtenSecurely = reader.decodeBool(forKey: requestCodingModeKey)
        guard reader.error == nil else { return nil }
        if writtenSecurely != reader.requiresSecureCoding {
            if reader.requiresSecureCoding {
                reader.failWithError(codingError())
            } else {
                reader.allowNilDecodedObject()
            }
            return nil
        }
    }
    let url = coder.decodeObject(of: NSURL.self, forKey: "NS.url") as URL?
    var state = RequestState(url: url)
    state.mainDocumentURL = coder.decodeObject(of: NSURL.self, forKey: "NS.mainDocumentURL") as URL?
    if coder.containsValue(forKey: "NS.cachePolicy") {
        state.cachePolicy = NSURLRequest.CachePolicy(rawValue: UInt(truncatingIfNeeded: coder.decodeInt64(forKey: "NS.cachePolicy")))!
    }
    if coder.containsValue(forKey: "NS.timeoutInterval") {
        state.timeoutInterval = coder.decodeDouble(forKey: "NS.timeoutInterval")
    }
    if coder.containsValue(forKey: "NS.networkServiceType") {
        state.networkServiceType = NSURLRequest.NetworkServiceType(rawValue: UInt(truncatingIfNeeded: coder.decodeInt64(forKey: "NS.networkServiceType")))!
    }
    if coder.containsValue(forKey: "NS.attribution") {
        state.attribution = NSURLRequest.Attribution(rawValue: UInt(truncatingIfNeeded: coder.decodeInt64(forKey: "NS.attribution")))!
    }
    if let method = coder.decodeObject(of: NSString.self, forKey: "NS.httpMethod") {
        state.httpMethod = method as String
    }
    state.cookiePartitionIdentifier = coder.decodeObject(of: NSString.self, forKey: "NS.cookiePartitionIdentifier") as String?
    let headerClasses: [AnyClass] = [NSDictionary.self, NSString.self]
    state.mergeHeaders(coder.decodeObject(of: headerClasses, forKey: "NS.allHTTPHeaderFields") as? [String: String])
    state.httpBody = coder.decodeObject(of: NSData.self, forKey: "NS.httpBody") as Data?
    for (key, property) in requestCodingFlags where coder.containsValue(forKey: key) {
        state[keyPath: property] = coder.decodeBool(forKey: key)
    }
    guard coder.error == nil else { return nil }
    return RequestStorage(state)
}
