// SPDX-License-Identifier: Apache-2.0

import ObjectiveC
import FoundationEssentials

// Defaults, header operations, and comparison follow the observations in URLRequest.md.
internal struct RequestState: Sendable {
    // Request copies retain property objects without operating on them.
    nonisolated(unsafe) var protocolProperties: [String: AnyObject] = [:]
    var archivedRequestMarker: Bool?
    var archivedBaseFlag = false
    var url: URL? = nil
    private(set) var hasExplicitCachePolicy = false
    private(set) var hasExplicitTimeout = false
    var cachePolicy: NSURLRequest.CachePolicy = .useProtocolCachePolicy {
        didSet { hasExplicitCachePolicy = true }
    }
    var timeoutInterval: TimeInterval = 60 {
        didSet {
            hasExplicitTimeout = true
            archivedBaseFlag = true
        }
    }
    var mainDocumentURL: URL? = nil
    var networkServiceType: NSURLRequest.NetworkServiceType = .default
    var allowsCellularAccess: Bool = true
    var allowsExpensiveNetworkAccess: Bool = true
    var allowsConstrainedNetworkAccess: Bool = true
    var allowsUltraConstrainedNetworkAccess: Bool = false
    var assumesHTTP3Capable: Bool = false
    var requiresDNSSECValidation: Bool = false
    var allowsPersistentDNS: Bool = false
    var cookiePartitionIdentifier: String? = nil
    var attribution: NSURLRequest.Attribution = .developer
    private(set) var allHTTPHeaderFields: [String : String]? = nil
    private var setHeaderNames: Set<String> = []
    private var headerNamesBeforeAppend: [String: String] = [:]
    var httpBody: Data? = nil
    // Request copies retain the stream reference. Request state never operates it.
    nonisolated(unsafe) private(set) var httpBodyStream: InputStream? = nil
    private(set) var hasExplicitHTTPBody = false
    var httpShouldHandleCookies: Bool = true
    private(set) var explicitPipelining: Bool?
    var httpShouldUsePipelining: Bool {
        get { explicitPipelining ?? false }
        set { explicitPipelining = newValue }
    }
    var explicitHTTPMethod: String?
    var httpMethod: String { explicitHTTPMethod ?? "GET" }

    mutating func setHTTPMethod(_ method: String?) {
        explicitHTTPMethod = method?.uppercased() ?? "GET"
    }

    func value(for field: String) -> String? {
        guard let key = headerKey(for: field) else { return nil }
        return allHTTPHeaderFields?[key]
    }

    private func headerKey(for field: String) -> String? {
        let folded = field.lowercased()
        return allHTTPHeaderFields?.keys.first { $0.lowercased() == folded }
    }

    mutating func setHeader(_ value: String?, for field: String) {
        if allHTTPHeaderFields == nil { allHTTPHeaderFields = [:] }
        if let value, value.utf8.contains(where: { $0 == 10 || $0 == 13 }) { return }
        let folded = field.lowercased()
        let name = headerNamesBeforeAppend[folded] ?? RequestHeaderSpelling.name(for: field, folded: folded)
        storeHeader(value, for: name)
        if value == nil {
            setHeaderNames.remove(folded)
        } else {
            setHeaderNames.insert(folded)
        }
    }

    private mutating func storeHeader(_ value: String?, for field: String, nameBeforeAppend: String? = nil) {
        let existing = headerKey(for: field)
        headerNamesBeforeAppend[field.lowercased()] = nameBeforeAppend
        if let existing { allHTTPHeaderFields?.removeValue(forKey: existing) }
        allHTTPHeaderFields?[field] = value
    }

    mutating func addHeader(_ value: String, for field: String) {
        if allHTTPHeaderFields == nil { allHTTPHeaderFields = [:] }
        guard !value.utf8.contains(where: { $0 == 10 || $0 == 13 }) else { return }
        let combined = self.value(for: field).map { $0 + "," + value } ?? value
        let folded = field.lowercased()
        let name = RequestHeaderSpelling.name(for: field, folded: folded)
        let previousWasSet = setHeaderNames.remove(folded) != nil
        let previousName = previousWasSet ? headerKey(for: field) : nil
        storeHeader(combined, for: name, nameBeforeAppend: previousName == name ? nil : previousName)
    }

    mutating func mergeHeaders(_ fields: [String: String]?) {
        guard let fields else { return }
        if allHTTPHeaderFields == nil { allHTTPHeaderFields = [:] }
        for (name, value) in fields { setHeader(value, for: name) }
    }

    mutating func setBody(_ data: Data?) {
        hasExplicitHTTPBody = true
        httpBody = data
        httpBodyStream = nil
        if data != nil && allHTTPHeaderFields == nil { allHTTPHeaderFields = [:] }
    }

    mutating func setBodyStream(_ stream: InputStream?) {
        hasExplicitHTTPBody = true
        httpBodyStream = stream
        httpBody = nil
    }

    private var comparisonHeaders: [String: String] {
        Dictionary(uniqueKeysWithValues: (allHTTPHeaderFields ?? [:]).map { ($0.key.lowercased(), $0.value) })
    }

    func matches(_ other: Self) -> Bool {
        url == other.url &&
        cachePolicy == other.cachePolicy &&
        mainDocumentURL == other.mainDocumentURL &&
        httpMethod == other.httpMethod &&
        comparisonHeaders == other.comparisonHeaders &&
        httpBodyStream === other.httpBodyStream &&
        allowsCellularAccess == other.allowsCellularAccess &&
        allowsExpensiveNetworkAccess == other.allowsExpensiveNetworkAccess &&
        allowsConstrainedNetworkAccess == other.allowsConstrainedNetworkAccess &&
        allowsUltraConstrainedNetworkAccess == other.allowsUltraConstrainedNetworkAccess &&
        assumesHTTP3Capable == other.assumesHTTP3Capable &&
        requiresDNSSECValidation == other.requiresDNSSECValidation &&
        allowsPersistentDNS == other.allowsPersistentDNS &&
        httpShouldHandleCookies == other.httpShouldHandleCookies &&
        attribution == other.attribution &&
        matchesProtocolProperties(other)
    }

    private func matchesProtocolProperties(_ other: Self) -> Bool {
        guard protocolProperties.count == other.protocolProperties.count else { return false }
        if protocolProperties.isEmpty { return true }
        return NSDictionary(dictionary: protocolProperties).isEqual(NSDictionary(dictionary: other.protocolProperties))
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(url)
        hasher.combine(cachePolicy)
    }

    init(url: URL?, cachePolicy: NSURLRequest.CachePolicy = .useProtocolCachePolicy, timeoutInterval: TimeInterval = 60,
         hasExplicitCachePolicy: Bool? = nil, hasExplicitTimeout: Bool? = nil) {
        self.url = url?.absoluteURL
        self.cachePolicy = cachePolicy
        self.timeoutInterval = timeoutInterval
        self.hasExplicitCachePolicy = hasExplicitCachePolicy ?? (cachePolicy != .useProtocolCachePolicy)
        self.hasExplicitTimeout = hasExplicitTimeout ?? (timeoutInterval != 60)
    }
}

internal final class RequestStorage: NSObject {
    var value: RequestState

    init(_ value: RequestState) {
        self.value = value
        super.init()
    }
}
