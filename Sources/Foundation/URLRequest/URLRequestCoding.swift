// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials

// URLRequest.md U28-U30 describe the observed round trips.
extension NSURLRequest: NSSecureCoding {
    @objc public class var supportsSecureCoding: Bool { true }

    @objc open func encode(with coder: NSCoder) {
        if let archiver = coder as? NSKeyedArchiver {
            archiver.withSharedStrings { encodeRequestArchive(requestState, with: archiver) }
            return
        }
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

// URLRequest.md U33. URL request archives have separate positional layouts.
private let securePropertyPrefix = "__nsurlrequest_proto_prop_obj_"

private let falseArchiveFields = [
    "allowOnlyPartitionedCookies", "allowPrivateAccessTokensForThirdParty",
    "blockTrackers", "failInsecureLoadWithHTTPSDNSRecord", "ignoreHSTS", "isWebSearchContent",
    "knownTracker", "preventHSTSStorage", "privacyProxyFailClosed",
    "privacyProxyFailClosedForUnreachableHosts", "privacyProxyFailClosedForUnreachableNonMainHosts",
    "privacyProxyStrictFailClosed", "prohibitPrivacyProxy", "requiresShortConnectionTimeout",
    "schemeWasUpgradedDueToDynamicHSTS", "unsafeAllowedInEarlyData",
    "useEnhancedPrivacyMode"
]

private let archiveFlags: [(String, WritableKeyPath<RequestState, Bool>, Bool, Int64)] = [
    ("allowsExpensiveNetworkAccess", \.allowsExpensiveNetworkAccess, true, 2),
    ("allowsConstrainedNetworkAccess", \.allowsConstrainedNetworkAccess, true, 2),
    ("allowsUCA", \.allowsUltraConstrainedNetworkAccess, false, 1),
    ("requiresDNSSECValidation", \.requiresDNSSECValidation, false, 1),
]

private let archiveBooleanFlags: [(String, WritableKeyPath<RequestState, Bool>)] = [
    ("assumesHTTP3Capable", \.assumesHTTP3Capable),
    ("allowsPersistentDNS", \.allowsPersistentDNS)
]

private let archiveHeaderPayloadKey = "__hhaa__"
private let archiveHeaderPayloadPrefix = "\r\n\r\n"

private enum RequestArchiveFlag {
    static let cookiesDisabled: Int64 = 1 << 1
    static let base: Int64 = 1 << 2
    static let cellularDisabled: Int64 = 1 << 3
    static let pipelining: Int64 = 1 << 6
    static let explicitCachePolicy: Int64 = 1 << 7
    static let explicitTimeout: Int64 = 1 << 8
}

private func encodeRequestArchive(_ state: RequestState, with coder: NSKeyedArchiver) {
    let hasHTTPProperties = state.explicitHTTPMethod != nil || state.allHTTPHeaderFields != nil ||
        state.httpBody != nil || state.hasExplicitHTTPBody || state.explicitPipelining != nil
    var numbers: [Int64: NSNumber] = [:]
    func number(_ value: Int64) -> NSNumber {
        if let existing = numbers[value] { return existing }
        let object = NSNumber(value: value)
        numbers[value] = object
        return object
    }
    let trueValue = NSNumber(value: true)
    let falseValue = NSNumber(value: false)
    func boolean(_ value: Bool) -> NSNumber { value ? trueValue : falseValue }
    coder.encodePositionalInteger(2)
    coder.encodePositionalInteger(9)
    coder.encodePositionalInteger(hasHTTPProperties ? 22 : 16)
    var flags = RequestArchiveFlag.base
    if !state.httpShouldHandleCookies { flags |= RequestArchiveFlag.cookiesDisabled }
    if !state.allowsCellularAccess { flags |= RequestArchiveFlag.cellularDisabled }
    if state.explicitPipelining != nil { flags |= RequestArchiveFlag.pipelining }
    if state.hasExplicitCachePolicy { flags |= RequestArchiveFlag.explicitCachePolicy }
    if state.hasExplicitTimeout { flags |= RequestArchiveFlag.explicitTimeout }
    let zeroTime = NSNumber(value: 0.0)
    var properties: [Any?] = [
        boolean(true), state.url?.absoluteURL, NSNumber(value: state.timeoutInterval),
        number(Int64(bitPattern: UInt64(state.cachePolicy.rawValue))), state.mainDocumentURL,
        boolean(state.httpShouldHandleCookies), number(flags), nil, nil, boolean(state.allowsCellularAccess),
        boolean(false), number(0), zeroTime, zeroTime,
        number(Int64(bitPattern: UInt64(state.networkServiceType.rawValue))), number(-1)
    ]
    if hasHTTPProperties {
        let headers = NSMutableDictionary()
        let arrays = NSMutableDictionary()
        for (name, value) in state.archiveHeaderFields.sorted(by: { $0.key < $1.key }) {
            headers.setObject(value, forKey: name as NSString)
            arrays.setObject(NSArray(array: [value]), forKey: name as NSString)
        }
        let payload = BinaryPropertyListWriter.data(of: arrays)!
        headers.setObject(archiveHeaderPayloadPrefix + payload.base64EncodedString(),
                          forKey: archiveHeaderPayloadKey as NSString)
        properties += [nil, NSNumber(value: Int64(2)), state.httpMethod, headers, state.httpBody, nil]
    }
    for (index, property) in properties.enumerated() {
        let key = coder.requiresSecureCoding ? securePropertyPrefix + String(index) : nil
        // URLRequest.md U38. The HTTP method has a separate reference from shared strings.
        if index == 18, let method = property as? String {
            coder.encodeUnsharedString(method, forKey: key)
        } else if let key {
            coder.encode(property, forKey: key)
        } else {
            coder.encode(property)
        }
    }
    if coder.requiresSecureCoding {
        coder.encode(nil, forKey: "__nsurlrequest_proto_props")
    } else {
        coder.encode(nil as Any?)
    }
    for key in falseArchiveFields { coder.encode(false, forKey: key) }
    for key in ["payloadTransmissionTimeout", "startTimeoutTime"] { coder.encode(0.0, forKey: key) }
    coder.encode(Int64(0), forKey: "allowedProtocolTypes")
    for (key, property) in archiveBooleanFlags { coder.encode(state[keyPath: property], forKey: key) }
    for key in ["boundInterfaceIdentifier", "contentDispositionEncodingFallbackArray", "trackerContext"] {
        coder.encode(nil, forKey: key)
    }
    coder.encode(state.cookiePartitionIdentifier, forKey: "cookiePartitionIdentifier")
    coder.encode(Int64(bitPattern: UInt64(state.attribution.rawValue)), forKey: "attribution")
    for (key, property, initial, nondefault) in archiveFlags {
        coder.encode(Int64(state[keyPath: property] == initial ? 0 : nondefault), forKey: key)
    }
}

private func decodeRequestArchive(_ coder: NSKeyedUnarchiver) -> RequestStorage? {
    let secureLayout = coder.containsValue(forKey: securePropertyPrefix + "0")
    guard secureLayout == coder.requiresSecureCoding else {
        if secureLayout { coder.allowNilDecodedObject() }
        return nil
    }
    func read(_ index: Int, _ classes: [AnyClass]) -> Any? {
        let key = secureLayout ? securePropertyPrefix + String(index) : "$" + String(index + 3)
        return coder.decodeObject(of: classes, forKey: key)
    }
    func number(_ index: Int) -> NSNumber? { read(index, [NSNumber.self]) as? NSNumber }
    guard coder.decodePositionalInteger(at: 0) == 2,
          coder.decodePositionalInteger(at: 1) == 9,
          let count = coder.decodePositionalInteger(at: 2),
          count == 16 || count == 22,
          let timeout = number(2), let policy = number(3), let cookies = number(5),
          let flags = number(6), let cellular = number(9), let service = number(14) else {
        return nil
    }
    var state = RequestState(
        url: read(1, [NSURL.self]) as? URL,
        cachePolicy: NSURLRequest.CachePolicy(rawValue: UInt(truncatingIfNeeded: policy.int64Value))!,
        timeoutInterval: timeout.doubleValue,
        hasExplicitCachePolicy: flags.int64Value & RequestArchiveFlag.explicitCachePolicy != 0,
        hasExplicitTimeout: flags.int64Value & RequestArchiveFlag.explicitTimeout != 0
    )
    // U33: decoding preserves the explicit assignment flag and resets its value to false.
    if flags.int64Value & RequestArchiveFlag.pipelining != 0 {
        state.httpShouldUsePipelining = false
    }
    state.httpShouldHandleCookies = cookies.boolValue
    state.networkServiceType = NSURLRequest.NetworkServiceType(rawValue: UInt(truncatingIfNeeded: service.int64Value))!
    state.mainDocumentURL = read(4, [NSURL.self]) as? URL
    state.allowsCellularAccess = cellular.boolValue
    if count == 22 {
        if let method = read(18, [NSString.self]) as? String { state.explicitHTTPMethod = method }
        if var headers = read(19, [NSDictionary.self, NSString.self]) as? [String: String] {
            if let payload = headers.removeValue(forKey: archiveHeaderPayloadKey),
               payload.hasPrefix(archiveHeaderPayloadPrefix),
               let bytes = Data(base64Encoded: String(payload.dropFirst(archiveHeaderPayloadPrefix.count))),
               let arrays = try? PropertyListSerialization.propertyList(from: bytes, format: nil) as? [String: [String]] {
                headers[archiveHeaderPayloadKey] = arrays[archiveHeaderPayloadKey]?.joined(separator: ",")
            }
            state.mergeHeaders(headers)
        }
        state.httpBody = read(20, [NSData.self]) as? Data
    }
    state.cookiePartitionIdentifier = coder.decodeObject(of: NSString.self, forKey: "cookiePartitionIdentifier") as String?
    state.attribution = NSURLRequest.Attribution(rawValue: UInt(truncatingIfNeeded: coder.decodeInt64(forKey: "attribution")))!
    for (key, property, initial, _) in archiveFlags {
        state[keyPath: property] = (coder.decodeInt64(forKey: key) == 0) == initial
    }
    for (key, property) in archiveBooleanFlags {
        state[keyPath: property] = coder.decodeBooleanOrInteger(forKey: key)
    }
    if coder.containsValue(forKey: "NS.networkServiceType") {
        state.networkServiceType = NSURLRequest.NetworkServiceType(rawValue: UInt(truncatingIfNeeded: coder.decodeInt64(forKey: "NS.networkServiceType")))!
    }
    if coder.containsValue(forKey: "NS.httpShouldHandleCookies") {
        state.httpShouldHandleCookies = coder.decodeBool(forKey: "NS.httpShouldHandleCookies")
    }
    guard coder.error == nil else { return nil }
    return RequestStorage(state)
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
    if let reader = coder as? NSKeyedUnarchiver, reader.containsValue(forKey: "$0") {
        return decodeRequestArchive(reader)
    }
    // URLRequest.md U32. A keyed request archive is read in its writer's coding mode.
    if let reader = coder as? NSKeyedUnarchiver, reader.containsValue(forKey: requestCodingModeKey) {
        let writtenSecurely = reader.decodeBool(forKey: requestCodingModeKey)
        guard reader.error == nil else { return nil }
        if writtenSecurely != reader.requiresSecureCoding {
            if reader.requiresSecureCoding {
                reader.failWithError(codingError(NSCoderValueNotFoundError))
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
        state.explicitHTTPMethod = method as String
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
