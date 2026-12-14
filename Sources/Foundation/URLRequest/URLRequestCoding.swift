// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials

// URLRequest.md U28-U30 describe the observed round trips.
extension NSURLRequest: NSSecureCoding {
    // docs/spec/Foundation/URLRequest.md C1 documents secure-coding support.
    @objc public class var supportsSecureCoding: Bool { true }

    @objc open func encode(with coder: NSCoder) {
        let state = requestState
        let isMutable = self is NSMutableURLRequest
        if let archiver = coder as? NSKeyedArchiver {
            archiver.withSharedStrings {
                encodeRequestArchive(state, isMutable: isMutable, with: archiver)
            }
        } else {
            encodeRequestArchive(state, isMutable: isMutable, with: coder)
        }
    }
}

// URLRequest.md U33. URL request archives have separate positional layouts.
private let protocolPropertiesKey = "__nsurlrequest_proto_props"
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

private let archiveFlags: [(String, WritableKeyPath<RequestState, Bool>, Bool, Int32)] = [
    ("allowsExpensiveNetworkAccess", \.allowsExpensiveNetworkAccess, true, 2),
    ("allowsConstrainedNetworkAccess", \.allowsConstrainedNetworkAccess, true, 2),
    ("allowsUCA", \.allowsUltraConstrainedNetworkAccess, false, 1),
    ("requiresDNSSECValidation", \.requiresDNSSECValidation, false, 1),
]

private let archiveBooleanFlags: [(String, WritableKeyPath<RequestState, Bool>)] = [
    ("assumesHTTP3Capable", \.assumesHTTP3Capable),
    ("allowsPersistentDNS", \.allowsPersistentDNS)
]

private let archiveTimeFields = ["payloadTransmissionTimeout", "startTimeoutTime"]
private let archiveOptionalObjectFields = [
    "boundInterfaceIdentifier", "contentDispositionEncodingFallbackArray", "trackerContext"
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

private func encodeRequestArchive(_ state: RequestState, isMutable: Bool, with coder: NSCoder) {
    let archiver = coder as? NSKeyedArchiver
    let keyed = coder.allowsKeyedCoding
    let secure = keyed && coder.requiresSecureCoding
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
    let prefix: [Int32] = [2, 9, hasHTTPProperties ? 22 : 16]
    for var value in prefix {
        if let archiver {
            archiver.encodePositionalInteger(Int64(value))
        } else {
            coder.encodeValue(ofObjCType: "i", at: &value)
        }
    }
    let requestMarker = state.archivedRequestMarker ?? isMutable
    // U54: mutable requests set bit 2 even when the archived marker is clear.
    let baseFlag = isMutable || requestMarker || state.archivedBaseFlag
    var flags = baseFlag ? RequestArchiveFlag.base : 0
    if !state.httpShouldHandleCookies { flags |= RequestArchiveFlag.cookiesDisabled }
    if !state.allowsCellularAccess { flags |= RequestArchiveFlag.cellularDisabled }
    if state.explicitPipelining != nil { flags |= RequestArchiveFlag.pipelining }
    if state.hasExplicitCachePolicy { flags |= RequestArchiveFlag.explicitCachePolicy }
    if state.hasExplicitTimeout { flags |= RequestArchiveFlag.explicitTimeout }
    let zeroTime = NSNumber(value: 0.0)
    var properties: [Any?] = [
        boolean(requestMarker), state.url?.absoluteURL, NSNumber(value: state.timeoutInterval),
        number(Int64(bitPattern: UInt64(state.cachePolicy.rawValue))), state.mainDocumentURL,
        boolean(state.httpShouldHandleCookies), number(flags), nil, nil, boolean(state.allowsCellularAccess),
        boolean(false), number(0), zeroTime, zeroTime,
        number(Int64(bitPattern: UInt64(state.networkServiceType.rawValue))), number(-1)
    ]
    if hasHTTPProperties {
        let headers = NSMutableDictionary()
        let arrays = NSMutableDictionary()
        for (name, value) in (state.allHTTPHeaderFields ?? [:]).sorted(by: { $0.key < $1.key }) {
            headers.setObject(value, forKey: name as NSString)
            arrays.setObject(NSArray(array: [value]), forKey: name as NSString)
        }
        let payload = BinaryPropertyListWriter.data(of: arrays)!
        headers.setObject(archiveHeaderPayloadPrefix + payload.base64EncodedString(),
                          forKey: archiveHeaderPayloadKey as NSString)
        properties += [nil, NSNumber(value: Int32(2)), state.httpMethod, headers, state.httpBody, nil]
    }
    for (index, property) in properties.enumerated() {
        let key = secure ? securePropertyPrefix + String(index) : nil
        // URLRequest.md U38. The HTTP method has a separate reference from shared strings.
        if index == 18, let archiver, let method = property as? String {
            archiver.encodeUnsharedString(method, forKey: key)
        } else if let key {
            coder.encode(property, forKey: key)
        } else {
            coder.encode(property)
        }
    }
    let protocolProperties = state.protocolProperties.filter {
        PropertyListSerialization.propertyList($0.value, isValidFor: .binary)
    }
    let archivedProperties = protocolProperties.isEmpty ? nil : NSDictionary(dictionary: protocolProperties)
    if secure {
        coder.encode(archivedProperties, forKey: protocolPropertiesKey)
    } else {
        coder.encode(archivedProperties)
    }
    guard keyed else { return }
    for key in falseArchiveFields { coder.encode(false, forKey: key) }
    for key in archiveTimeFields { coder.encode(0.0, forKey: key) }
    coder.encodeCInt(0, forKey: "allowedProtocolTypes")
    for (key, property) in archiveBooleanFlags { coder.encode(state[keyPath: property], forKey: key) }
    for key in archiveOptionalObjectFields {
        coder.encode(nil, forKey: key)
    }
    coder.encode(state.cookiePartitionIdentifier, forKey: "cookiePartitionIdentifier")
    coder.encode(Int(bitPattern: state.attribution.rawValue), forKey: "attribution")
    for (key, property, initial, nondefault) in archiveFlags {
        coder.encodeCInt(state[keyPath: property] == initial ? 0 : nondefault, forKey: key)
    }
}

private func decodeRequestArchive(_ coder: NSKeyedUnarchiver) -> RequestStorage? {
    guard coder.containsValue(forKey: "$0") else { return nil }
    let secureLayout = coder.containsValue(forKey: securePropertyPrefix + "0")
    guard secureLayout == coder.requiresSecureCoding else {
        if secureLayout { coder.allowNilDecodedObject() }
        return nil
    }
    func read(_ index: Int, _ classes: [AnyClass]) -> Any? {
        let key = secureLayout ? securePropertyPrefix + String(index) : "$" + String(index + 3)
        return coder.decodeObject(of: classes, forKey: key)
    }
    guard coder.decodePositionalInteger(at: 0) == 2,
          coder.decodePositionalInteger(at: 1) == 9,
          let count = coder.decodePositionalInteger(at: 2),
          count == 16 || count == 22,
          var state = decodeRequestProperties(count: Int(count), read: read) else { return nil }
    let propertiesKey = secureLayout ? protocolPropertiesKey : "$" + String(Int(count) + 3)
    if coder.containsValue(forKey: propertiesKey) {
        state.protocolProperties = protocolProperties(from: coder.decodeObject(of: protocolPropertyClasses, forKey: propertiesKey))
    }
    state.cookiePartitionIdentifier = coder.decodeObject(of: NSString.self, forKey: "cookiePartitionIdentifier") as String?
    let attribution = UInt(truncatingIfNeeded: coder.decodeInt64(forKey: "attribution"))
    decodeNamedRequestProperties(
        attribution: attribution, int: coder.decodeInt64(forKey:), bool: coder.decodeBool(forKey:), into: &state
    )
    guard coder.error == nil else { return nil }
    return RequestStorage(state)
}

private func decodeRequestProperties(count: Int, read: (Int, [AnyClass]) -> Any?) -> RequestState? {
    func number(_ index: Int) -> NSNumber? { read(index, [NSNumber.self]) as? NSNumber }
    guard let timeout = number(2), let policy = number(3), let cookies = number(5),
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
    state.archivedRequestMarker = number(0)?.boolValue
    state.archivedBaseFlag = flags.int64Value & RequestArchiveFlag.base != 0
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
    return state
}

private func decodeNamedRequestProperties(
    attribution: UInt, int: (String) -> Int64, bool: (String) -> Bool, into state: inout RequestState
) {
    state.attribution = NSURLRequest.Attribution(rawValue: attribution)!
    for (key, property, initial, _) in archiveFlags {
        state[keyPath: property] = (int(key) == 0) == initial
    }
    for (key, property) in archiveBooleanFlags {
        state[keyPath: property] = bool(key)
    }
}

private var protocolPropertyClasses: [AnyClass] {
    [NSDictionary.self, NSArray.self, NSString.self, NSNumber.self, NSData.self, NSDate.self]
}

private func protocolProperties(from object: Any?) -> [String: AnyObject] {
    (object as? [String: AnyObject]) ?? [:]
}

private func decodeCustomRequestArchive(_ coder: NSCoder) -> RequestStorage? {
    func readInteger() -> Int32 {
        var value: Int32 = 0
        coder.decodeValue(ofObjCType: "i", at: &value)
        return value
    }
    guard readInteger() == 2, readInteger() == 9 else { return nil }
    let count = Int(readInteger())
    guard count == 16 || count == 22 else { return nil }

    let keyed = coder.allowsKeyedCoding
    let secure = keyed && coder.requiresSecureCoding
    let properties: [Any?]
    let archivedProperties: Any?
    if secure {
        properties = (0..<count).map { coder.decodeObject(of: [], forKey: securePropertyPrefix + String($0)) }
        archivedProperties = coder.decodeObject(of: [], forKey: protocolPropertiesKey)
    } else {
        properties = (0..<count).map { _ in coder.decodeObject() }
        archivedProperties = coder.decodeObject()
    }
    guard var state = decodeRequestProperties(count: count, read: { index, _ in properties[index] }) else {
        return nil
    }
    state.protocolProperties = protocolProperties(from: archivedProperties)
    if secure {
        decodeSecureCustomRequestFields(coder, into: &state)
    } else if keyed {
        state.cookiePartitionIdentifier = coder.decodeObject(forKey: "cookiePartitionIdentifier") as? String
        for key in archiveOptionalObjectFields { _ = coder.decodeObject(forKey: key) }
        for key in falseArchiveFields { _ = coder.decodeBool(forKey: key) }
        for key in archiveTimeFields { _ = coder.decodeDouble(forKey: key) }
        _ = coder.decodeCInt(forKey: "allowedProtocolTypes")
        decodeNamedRequestProperties(
            attribution: UInt(bitPattern: coder.decodeInteger(forKey: "attribution")),
            int: { Int64(coder.decodeCInt(forKey: $0)) },
            bool: coder.decodeBool(forKey:), into: &state
        )
    }
    guard coder.error == nil else { return nil }
    return RequestStorage(state)
}

// Custom secure coders observe the named reads, including their order and allowed classes (U49).
private func decodeSecureCustomRequestFields(_ coder: NSCoder, into state: inout RequestState) {
    _ = coder.decodeDouble(forKey: "startTimeoutTime")
    for key in ["requiresShortConnectionTimeout", "preventHSTSStorage", "ignoreHSTS",
                "schemeWasUpgradedDueToDynamicHSTS"] {
        _ = coder.decodeBool(forKey: key)
    }
    _ = coder.decodeDouble(forKey: "payloadTransmissionTimeout")
    _ = coder.decodeCInt(forKey: "allowedProtocolTypes")
    _ = coder.decodeObject(of: NSString.self, forKey: "boundInterfaceIdentifier")
    for (key, property, initial, _) in archiveFlags.dropLast() {
        state[keyPath: property] = (coder.decodeCInt(forKey: key) == 0) == initial
    }
    state.assumesHTTP3Capable = coder.decodeBool(forKey: "assumesHTTP3Capable")
    state.attribution = NSURLRequest.Attribution(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "attribution")))!
    _ = coder.decodeBool(forKey: "knownTracker")
    _ = coder.decodeObject(of: NSString.self, forKey: "trackerContext")
    state.cookiePartitionIdentifier = coder.decodeObject(of: NSString.self, forKey: "cookiePartitionIdentifier") as String?
    for key in ["privacyProxyFailClosed", "privacyProxyStrictFailClosed",
                "privacyProxyFailClosedForUnreachableNonMainHosts", "privacyProxyFailClosedForUnreachableHosts"] {
        _ = coder.decodeBool(forKey: key)
    }
    state.requiresDNSSECValidation = coder.decodeCInt(forKey: "requiresDNSSECValidation") != 0
    state.allowsPersistentDNS = coder.decodeBool(forKey: "allowsPersistentDNS")
    for key in ["prohibitPrivacyProxy", "allowPrivateAccessTokensForThirdParty", "useEnhancedPrivacyMode",
                "blockTrackers", "failInsecureLoadWithHTTPSDNSRecord", "isWebSearchContent",
                "allowOnlyPartitionedCookies", "unsafeAllowedInEarlyData"] {
        _ = coder.decodeBool(forKey: key)
    }
    _ = coder.decodeObject(of: [NSArray.self, NSNumber.self], forKey: "contentDispositionEncodingFallbackArray")
}

@_cdecl("_NashiDecodeRequestState")
internal func decodeRequestState(_ coder: NSCoder) -> AnyObject? {
    if let unarchiver = coder as? NSKeyedUnarchiver {
        return decodeRequestArchive(unarchiver)
    }
    return decodeCustomRequestArchive(coder)
}
