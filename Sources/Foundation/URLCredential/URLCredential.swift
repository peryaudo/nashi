// SPDX-License-Identifier: Apache-2.0
// The declarations of the area Foundation/URLCredential (docs/spec/Foundation/URLCredential.md),
// from https://developer.apple.com/documentation/foundation/urlcredential,
// https://developer.apple.com/documentation/foundation/urlprotectionspace,
// https://developer.apple.com/documentation/foundation/urlauthenticationchallenge,
// https://developer.apple.com/documentation/foundation/urlauthenticationchallengesender and the
// pages of their members. The Objective-C names are the ones those pages give for Objective-C.
import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

#if canImport(Security)
import Security
#endif

// Version 3 keyed dictionaries observed in docs/spec/Foundation/URLCredential.md.
private enum AuthenticationArchive {
    static let credentialKey = "__nsurlcredential_proto_plist"
    static let spaceKey = "__nsurlprotectionspace_proto_plist"
    static let challengeKey = "__nsurlauthenticationchallenge_proto_plist"
    static let errorTag = 2621443
    static let urlTag = 2686979

    static func fields(_ coder: NSCoder, key: String, kind: String) -> NSDictionary? {
        let classes: [AnyClass] = [NSDictionary.self, NSString.self, NSNumber.self, URLResponse.self]
        guard let fields = coder.decodeObject(of: classes, forKey: key) as? NSDictionary,
              fields["_kind"] as? String == kind, integer(fields["_version"]) == 3
        else { return nil }
        return fields
    }

    static func integer(_ value: Any?) -> Int? {
        guard let number = value as? NSNumber, !number.isBoolean else { return nil }
        switch number.contents {
        case .integer(let value): return Int(exactly: value)
        case .unsigned(let value): return Int(exactly: value)
        case .float, .double: return nil
        }
    }

    static func persistence(_ value: Any?) -> URLCredential.Persistence? {
        guard let number = value as? NSNumber, !number.isBoolean else { return nil }
        switch number.contents {
        case .integer(let value): return URLCredential.Persistence(rawValue: UInt(truncatingIfNeeded: value) &- 1)
        case .unsigned(let value): return URLCredential.Persistence(rawValue: UInt(truncatingIfNeeded: value) &- 1)
        case .float, .double: return nil
        }
    }

    final class Builder {
        private var numbers: [UInt: NSNumber] = [:]
        private var strings: [String: NSString] = [:]
        private var dictionaryOrder: [ObjectIdentifier: [NSString]] = [:]
        private var activeErrors: Set<ObjectIdentifier> = []

        func number(_ value: UInt) -> NSNumber {
            if let number = numbers[value] { return number }
            let number = NSNumber(value: value)
            numbers[value] = number
            return number
        }

        func number(_ value: Int) -> NSNumber {
            guard let unsigned = UInt(exactly: value) else { return NSNumber(value: value) }
            return number(unsigned)
        }

        func string(_ value: String) -> NSString {
            if let string = strings[value] { return string }
            let string = NSString(string: value)
            strings[value] = string
            return string
        }

        func dictionary(_ entries: [(String, Any)]) -> NSMutableDictionary {
            let dictionary = NSMutableDictionary()
            let keys = entries.map { string($0.0) }
            for (key, entry) in zip(keys, entries) {
                dictionary.setObject(entry.1, forKey: key)
            }
            dictionaryOrder[ObjectIdentifier(dictionary)] = keys
            return dictionary
        }

        func encode(_ dictionary: NSDictionary, forKey key: String, with coder: NSCoder) {
            if let archiver = coder as? NSKeyedArchiver {
                archiver.withDictionaryOrder(dictionaryOrder) {
                    archiver.encode(dictionary, forKey: key)
                }
            } else {
                coder.encode(dictionary, forKey: key)
            }
        }

        func errorFields(_ error: NSError) -> NSMutableDictionary? {
            let identity = ObjectIdentifier(error)
            guard activeErrors.insert(identity).inserted else { return nil }
            defer { activeErrors.remove(identity) }
            let info = error.userInfo
            var fields: [(String, Any)] = []
            for key in info.keys.sorted() {
                let value = info[key]
                if let text = value as? String {
                    fields.append((key, NSString(string: text)))
                } else if let numeric = value as? NSNumber {
                    fields.append((key, AuthenticationArchive.integer(numeric).map(number) ?? numeric))
                } else if let url = value as? URL {
                    fields.append((key, (AuthenticationArchive.urlTag, NSString(string: url.absoluteString))))
                } else if let nested = value as? NSError,
                          let archived = errorFields(nested) {
                    fields.append((key, (AuthenticationArchive.errorTag, archived)))
                } else {
                    return nil
                }
            }
            return dictionary([
                ("code", number(error.code)),
                ("userinfo", pairedFields(fields, countFirst: true)),
                ("domain", string(error.domain)),
            ])
        }

        func pairedFields(_ fields: [(String, Any)], countFirst: Bool = false) -> NSMutableDictionary {
            var keys: [(String, Any)] = []
            var values: [(String, Any)] = []
            for (index, field) in fields.enumerated() {
                let slot = "ix\(index)"
                keys.append((slot, dictionary([("kind", number(2031619)), ("valu", string(field.0))])))
                let tag: Int
                let value: Any
                if let (explicitTag, payload) = field.1 as? (Int, Any) {
                    tag = explicitTag
                    value = payload
                } else if let scalar = field.1 as? NSNumber {
                    tag = scalar.isBoolean ? 1900547 : 1966083
                    value = scalar
                } else {
                    tag = 2031619
                    value = field.1
                }
                values.append((slot, dictionary([("kind", number(tag)), ("valu", value)])))
            }
            let count = ("count", number(fields.count))
            // The paired dictionaries traverse the same indexed slots.
            let order = [0, 3, 6, -1, 2, 5, 1, 4]
            func ordered(_ entries: [(String, Any)]) -> NSMutableDictionary {
                if countFirst { return dictionary([count] + entries) }
                return dictionary(order.compactMap { index in
                    if index == -1 { return count }
                    return index < entries.count ? entries[index] : nil
                })
            }
            return dictionary([("keys", ordered(keys)), ("vals", ordered(values))])
        }
    }

    static func unpairFields(_ nested: NSDictionary) -> NSDictionary? {
        guard let keys = nested["keys"] as? NSDictionary,
              let values = nested["vals"] as? NSDictionary,
              let count = integer(keys["count"]),
              count >= 0, count == keys.count - 1, count == values.count - 1,
              integer(values["count"]) == count
        else { return nil }

        let fields = NSMutableDictionary()
        for index in 0..<count {
            let slot = "ix\(index)"
            guard let key = (keys[slot] as? NSDictionary)?["valu"] as? NSString,
                  let value = (values[slot] as? NSDictionary)?["valu"],
                  fields[key] == nil
            else { return nil }
            fields.setObject(value, forKey: key)
        }
        return fields
    }

    static func decodeError(_ fields: NSDictionary) -> NSError? {
        var activeErrors: Set<ObjectIdentifier> = []
        return decodeError(fields, activeErrors: &activeErrors)
    }

    private static func decodeError(_ fields: NSDictionary, activeErrors: inout Set<ObjectIdentifier>) -> NSError? {
        let identity = ObjectIdentifier(fields)
        guard activeErrors.insert(identity).inserted else { return nil }
        defer { activeErrors.remove(identity) }
        guard let domain = fields["domain"] as? String,
              let code = integer(fields["code"]),
              let paired = fields["userinfo"] as? NSDictionary,
              var info = unpairFields(paired) as? [String: Any]
        else { return nil }
        for index in 0..<info.count {
            let slotKey = "ix\(index)"
            guard let key = ((paired["keys"] as? NSDictionary)?[slotKey] as? NSDictionary)?["valu"] as? String,
                  let slot = (paired["vals"] as? NSDictionary)?[slotKey] as? NSDictionary,
                  let value = info[key]
            else { return nil }
            switch integer(slot["kind"]) {
            case urlTag:
                guard let text = value as? String, let url = URL(string: text) else { return nil }
                info[key] = url
            case errorTag:
                guard let nested = value as? NSDictionary,
                      let error = decodeError(nested, activeErrors: &activeErrors)
                else { return nil }
                info[key] = error
            default:
                guard value is String || value is NSNumber else { return nil }
            }
        }
        return NSError(domain: domain, code: code, userInfo: info)
    }
}

@objc(NSURLCredential)
open class URLCredential: NSObject, NSSecureCoding, NSCopying {
    private let username: String
    private let secret: String
    private let storageDuration: Persistence

    @objc(initWithUser:password:persistence:)
    public init(user: String, password: String, persistence: URLCredential.Persistence) {
        username = user
        secret = password
        storageDuration = persistence
        super.init()
    }

    #if canImport(Security)
    public init(trust: SecTrust) {
        nashiUnimplemented("URLCredential.init(trust:)")
    }

    public init(identity: SecIdentity, certificates certArray: [Any]?, persistence: URLCredential.Persistence) {
        nashiUnimplemented("URLCredential.init(identity:certificates:persistence:)")
    }

    // docs/spec/Foundation/URLCredential.md, U-C3.
    open var identity: SecIdentity? { nil }
    #endif

    public required init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding,
              coder.containsValue(forKey: AuthenticationArchive.credentialKey),
              let fields = AuthenticationArchive.fields(coder, key: AuthenticationArchive.credentialKey,
                                                        kind: "credential"),
              let contents = Self.decodeFields(fields)
        else { return nil }
        (username, secret, storageDuration) = contents
        super.init()
    }

    // docs/spec/Foundation/URLCredential.md, U-C4.
    open class var supportsSecureCoding: Bool { true }

    private static func decodeFields(_ fields: NSDictionary) -> (String, String, Persistence)? {
        guard fields["_kind"] as? String == "credential",
              AuthenticationArchive.integer(fields["_version"]) == 3,
              AuthenticationArchive.integer(fields["credKind"]) == 0,
              let username = fields["username"] as? String,
              let password = fields["password"] as? String,
              let duration = AuthenticationArchive.persistence(fields["persistence"])
        else { return nil }
        return (username, password, duration)
    }

    fileprivate convenience init?(archive: NSDictionary) {
        guard let (username, password, duration) = Self.decodeFields(archive) else { return nil }
        self.init(user: username, password: password, persistence: duration)
    }

    fileprivate func archiveFields(_ archive: AuthenticationArchive.Builder) -> [(String, Any)] {
        let code = Int(Int32(truncatingIfNeeded: storageDuration.rawValue &+ 1))
        return [
            ("persistence", archive.number(code)),
            ("username", NSString(string: username)), ("_version", archive.number(3)),
            ("password", NSString(string: secret)), ("credKind", archive.number(0)),
            ("_kind", archive.string("credential")),
        ]
    }

    open func encode(with coder: NSCoder) {
        let archive = AuthenticationArchive.Builder()
        archive.encode(archive.dictionary(archiveFields(archive)), forKey: AuthenticationArchive.credentialKey, with: coder)
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    /// An equal credential that is another object, as a delegate's answer reaches a sender.
    internal func instanceCopy() -> URLCredential {
        URLCredential(user: username, password: secret, persistence: storageDuration)
    }

    open var user: String? { username }
    open var password: String? { secret }
    // docs/spec/Foundation/URLCredential.md, U-C1–U-C2.
    open var hasPassword: Bool { true }
    open var persistence: URLCredential.Persistence { storageDuration }
    // docs/spec/Foundation/URLCredential.md, U-C3.
    open var certificates: [Any] { [] }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? URLCredential else { return false }
        return username == other.username && secret == other.secret && storageDuration == other.storageDuration
    }

    open override var hash: Int {
        var hasher = Hasher()
        hasher.combine(username)
        hasher.combine(secret)
        hasher.combine(storageDuration)
        return hasher.finalize()
    }

    open override var description: String { "<NSURLCredential user=\(username)>" }
}

extension URLCredential: @unchecked Sendable {}

extension URLCredential {
    public typealias Persistence = __NSURLCredentialPersistence
}

@objc(NSURLProtectionSpace)
open class URLProtectionSpace: NSObject, NSSecureCoding, NSCopying {
    private struct Fields: Hashable {
        let host: String
        let port: Int
        let scheme: String
        let realm: String?
        let method: String
        let proxy: Bool

        private var comparableRealm: String { realm ?? "" }

        static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.host == rhs.host && lhs.port == rhs.port && lhs.scheme == rhs.scheme
                && lhs.comparableRealm == rhs.comparableRealm && lhs.method == rhs.method && lhs.proxy == rhs.proxy
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(host)
            hasher.combine(port)
            hasher.combine(scheme)
            hasher.combine(comparableRealm)
            hasher.combine(method)
            hasher.combine(proxy)
        }
    }

    private let fields: Fields

    /// An equal space that is another object, as a delegate is given it.
    internal func instanceCopy() -> URLProtectionSpace {
        URLProtectionSpace(fields: fields)
    }

    private init(fields: Fields) {
        self.fields = fields
        super.init()
    }

    private static let archiveTypes: [Int: (scheme: String, proxy: Bool)] = [
        1: (NSURLProtectionSpaceHTTP, false),
        2: (NSURLProtectionSpaceHTTPS, false),
        3: (ftpProtectionSpaceScheme, false),
        5: (NSURLProtectionSpaceHTTP, true),
        6: (NSURLProtectionSpaceHTTPS, true),
        7: (ftpProtectionSpaceScheme, true),
        8: (NSURLProtectionSpaceSOCKSProxy, true),
    ]

    private static let archiveMethods: [Int: String] = [
        1: NSURLAuthenticationMethodDefault,
        2: NSURLAuthenticationMethodHTTPBasic,
        3: NSURLAuthenticationMethodHTTPDigest,
        4: NSURLAuthenticationMethodHTMLForm,
        5: NSURLAuthenticationMethodNTLM,
        6: NSURLAuthenticationMethodNegotiate,
        7: NSURLAuthenticationMethodClientCertificate,
        8: NSURLAuthenticationMethodServerTrust,
    ]

    private static func decodeFields(_ archive: NSDictionary) -> Fields? {
        guard let host = archive["host"] as? String,
              let port = AuthenticationArchive.integer(archive["port"]),
              let typeCode = AuthenticationArchive.integer(archive["type"]),
              let type = archiveTypes[typeCode],
              let methodCode = AuthenticationArchive.integer(archive["scheme"]),
              let method = archiveMethods[methodCode]
        else { return nil }

        return Fields(host: host, port: port, scheme: type.scheme,
                      realm: type.proxy ? nil : archive["realm"] as? String,
                      method: method, proxy: type.proxy)
    }

    fileprivate convenience init?(archive: NSDictionary) {
        guard archive["_kind"] as? String == "protection_space",
              AuthenticationArchive.integer(archive["_version"]) == 3,
              let fields = Self.decodeFields(archive)
        else { return nil }
        if fields.proxy {
            self.init(proxyHost: fields.host, port: fields.port, type: fields.scheme,
                      realm: nil, authenticationMethod: fields.method)
        } else {
            self.init(host: fields.host, port: fields.port, protocol: fields.scheme,
                      realm: fields.realm, authenticationMethod: fields.method)
        }
    }

    fileprivate func archiveFields(_ archive: AuthenticationArchive.Builder) -> [(String, Any)]? {
        guard let type = Self.archiveTypes.first(where: {
                  $0.value.scheme == fields.scheme && $0.value.proxy == fields.proxy
              })?.key,
              let method = Self.archiveMethods.first(where: { $0.value == fields.method })?.key
        else { return nil }

        let port = ("port", archive.number(fields.port))
        let version = ("_version", archive.number(3))
        let host = ("host", NSString(string: fields.host))
        let scheme = ("scheme", archive.number(method))
        let kind = ("_kind", archive.string("protection_space"))
        let typeField = ("type", archive.number(type))
        guard let realm = fields.realm else { return [port, version, host, typeField, scheme, kind] }
        return [port, scheme, version, kind, host, ("realm", NSString(string: realm)), typeField]
    }

    private static func scheme(_ scheme: String?, proxy: Bool) -> String {
        switch scheme {
        case NSURLProtectionSpaceHTTPS:
            return NSURLProtectionSpaceHTTPS
        case ftpProtectionSpaceScheme:
            return ftpProtectionSpaceScheme
        case NSURLProtectionSpaceSOCKSProxy where proxy:
            return NSURLProtectionSpaceSOCKSProxy
        default:
            return NSURLProtectionSpaceHTTP
        }
    }

    private static func method(_ method: String?) -> String {
        switch method {
        case NSURLAuthenticationMethodHTTPBasic:
            return NSURLAuthenticationMethodHTTPBasic
        case NSURLAuthenticationMethodHTTPDigest:
            return NSURLAuthenticationMethodHTTPDigest
        case NSURLAuthenticationMethodHTMLForm:
            return NSURLAuthenticationMethodHTMLForm
        case NSURLAuthenticationMethodNegotiate:
            return NSURLAuthenticationMethodNegotiate
        case NSURLAuthenticationMethodNTLM:
            return NSURLAuthenticationMethodNTLM
        case NSURLAuthenticationMethodClientCertificate:
            return NSURLAuthenticationMethodClientCertificate
        case NSURLAuthenticationMethodServerTrust:
            return NSURLAuthenticationMethodServerTrust
        default:
            return NSURLAuthenticationMethodDefault
        }
    }

    @objc(initWithHost:port:protocol:realm:authenticationMethod:)
    public init(host: String, port: Int, protocol: String?, realm: String?, authenticationMethod: String?) {
        fields = Fields(host: host, port: port, scheme: Self.scheme(`protocol`, proxy: false),
                        realm: realm, method: Self.method(authenticationMethod), proxy: false)
        super.init()
    }

    @objc(initWithProxyHost:port:type:realm:authenticationMethod:)
    public init(proxyHost host: String, port: Int, type: String?, realm: String?, authenticationMethod: String?) {
        fields = Fields(host: host, port: port, scheme: Self.scheme(type, proxy: true),
                        realm: nil, method: Self.method(authenticationMethod), proxy: true)
        super.init()
    }

    public required init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding,
              coder.containsValue(forKey: AuthenticationArchive.spaceKey),
              let archive = AuthenticationArchive.fields(coder, key: AuthenticationArchive.spaceKey,
                                                         kind: "protection_space"),
              let fields = Self.decodeFields(archive)
        else { return nil }
        self.fields = fields
        super.init()
    }

    // docs/spec/Foundation/URLCredential.md, U-S7.
    open class var supportsSecureCoding: Bool { true }

    open func encode(with coder: NSCoder) {
        let archive = AuthenticationArchive.Builder()
        if let entries = archiveFields(archive) {
            archive.encode(archive.dictionary(entries), forKey: AuthenticationArchive.spaceKey, with: coder)
            return
        }
        nashiUnimplemented("URLProtectionSpace.encode(with:)")
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    open var authenticationMethod: String { fields.method }
    #if canImport(Security)
    open var serverTrust: SecTrust? {
        nashiUnimplemented("URLProtectionSpace.serverTrust")
    }
    #endif

    // docs/spec/Foundation/URLCredential.md, U-S6.
    open var distinguishedNames: [Data]? { nil }
    open var host: String { fields.host }
    open var port: Int { fields.port }
    open var `protocol`: String? { fields.scheme }
    open var proxyType: String? { fields.proxy ? fields.scheme : nil }
    open var realm: String? { fields.realm }

    open var receivesCredentialSecurely: Bool {
        if !fields.proxy && fields.scheme == NSURLProtectionSpaceHTTPS { return true }
        switch fields.method {
        case NSURLAuthenticationMethodHTTPDigest, NSURLAuthenticationMethodNegotiate, NSURLAuthenticationMethodNTLM,
             NSURLAuthenticationMethodClientCertificate, NSURLAuthenticationMethodServerTrust:
            return true
        default:
            return false
        }
    }

    open override func isProxy() -> Bool { fields.proxy }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? URLProtectionSpace else { return false }
        return fields == other.fields
    }

    open override var hash: Int { fields.hashValue }

    open override var description: String { "<NSURLProtectionSpace \(host):\(port)>" }
}

extension URLProtectionSpace: @unchecked Sendable {}

// docs/spec/Foundation/URLCredential.md, U-K2.
public var NSURLAuthenticationMethodDefault: String { "NSURLAuthenticationMethodDefault" }

// docs/spec/Foundation/URLCredential.md, U-K2.
public var NSURLAuthenticationMethodHTTPBasic: String { "NSURLAuthenticationMethodHTTPBasic" }

// docs/spec/Foundation/URLCredential.md, U-K2.
public var NSURLAuthenticationMethodHTTPDigest: String { "NSURLAuthenticationMethodHTTPDigest" }

// docs/spec/Foundation/URLCredential.md, U-K2.
public var NSURLAuthenticationMethodHTMLForm: String { "NSURLAuthenticationMethodHTMLForm" }

// docs/spec/Foundation/URLCredential.md, U-K2.
public var NSURLAuthenticationMethodNegotiate: String { "NSURLAuthenticationMethodNegotiate" }

// docs/spec/Foundation/URLCredential.md, U-K2.
public var NSURLAuthenticationMethodNTLM: String { "NSURLAuthenticationMethodNTLM" }

// docs/spec/Foundation/URLCredential.md, U-K2.
@available(iOS 3.0, *)
public var NSURLAuthenticationMethodClientCertificate: String { "NSURLAuthenticationMethodClientCertificate" }

// docs/spec/Foundation/URLCredential.md, U-K2.
@available(iOS 3.0, *)
public var NSURLAuthenticationMethodServerTrust: String { "NSURLAuthenticationMethodServerTrust" }

// docs/spec/Foundation/URLCredential.md, U-K2.
public var NSURLProtectionSpaceHTTP: String { "http" }

// docs/spec/Foundation/URLCredential.md, U-K2.
public var NSURLProtectionSpaceHTTPS: String { "https" }

private let ftpProtectionSpaceScheme = "ftp"

@available(iOS, introduced: 2.0, deprecated: 18.4)
public var NSURLProtectionSpaceFTP: String { ftpProtectionSpaceScheme }

// docs/spec/Foundation/URLCredential.md, U-K2.
public var NSURLProtectionSpaceHTTPProxy: String { "http" }

// docs/spec/Foundation/URLCredential.md, U-K2.
public var NSURLProtectionSpaceHTTPSProxy: String { "https" }

@available(iOS, introduced: 2.0, deprecated: 18.4)
public var NSURLProtectionSpaceFTPProxy: String { ftpProtectionSpaceScheme }

// docs/spec/Foundation/URLCredential.md, U-K2.
public var NSURLProtectionSpaceSOCKSProxy: String { "SOCKS" }

@objc(NSURLAuthenticationChallengeSender)
public protocol URLAuthenticationChallengeSender: NSObjectProtocol, Sendable {
    @objc(useCredential:forAuthenticationChallenge:)
    func use(_ credential: URLCredential, for challenge: URLAuthenticationChallenge)

    @objc(continueWithoutCredentialForAuthenticationChallenge:)
    func continueWithoutCredential(for challenge: URLAuthenticationChallenge)

    @objc(cancelAuthenticationChallenge:)
    func cancel(_ challenge: URLAuthenticationChallenge)

    @objc(performDefaultHandlingForAuthenticationChallenge:)
    optional func performDefaultHandling(for challenge: URLAuthenticationChallenge)

    @objc(rejectProtectionSpaceAndContinueWithChallenge:)
    optional func rejectProtectionSpaceAndContinue(with challenge: URLAuthenticationChallenge)
}

@objc(NSURLAuthenticationChallenge)
open class URLAuthenticationChallenge: NSObject, NSSecureCoding {
    private let space: URLProtectionSpace
    private let credential: URLCredential?
    private let failureCount: Int
    private let response: URLResponse?
    private let failure: (any Error)?
    private let challengeSender: (any URLAuthenticationChallengeSender)?

    @objc(initWithProtectionSpace:proposedCredential:previousFailureCount:failureResponse:error:sender:)
    public init(protectionSpace space: URLProtectionSpace, proposedCredential credential: URLCredential?,
                previousFailureCount: Int, failureResponse response: URLResponse?, error: (any Error)?,
                sender: any URLAuthenticationChallengeSender) {
        self.space = space
        self.credential = credential
        failureCount = previousFailureCount
        self.response = response
        failure = error
        challengeSender = sender
        super.init()
    }

    @objc(initWithAuthenticationChallenge:sender:)
    public init(authenticationChallenge challenge: URLAuthenticationChallenge,
                sender: any URLAuthenticationChallengeSender) {
        space = challenge.protectionSpace
        credential = challenge.proposedCredential
        failureCount = challenge.previousFailureCount
        response = challenge.failureResponse
        failure = challenge.error
        challengeSender = sender
        super.init()
    }

    public required init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding,
              coder.containsValue(forKey: AuthenticationArchive.challengeKey)
        else { return nil }
        guard let archive = AuthenticationArchive.fields(coder, key: AuthenticationArchive.challengeKey,
                                                         kind: "auth_challenge"),
              let encodedSpace = archive["space"] as? NSDictionary,
              let spaceFields = AuthenticationArchive.unpairFields(encodedSpace),
              let space = URLProtectionSpace(archive: spaceFields),
              let count = AuthenticationArchive.integer(archive["count"])
        else { return nil }
        var proposed: URLCredential?
        if let encoded = archive["proposed"] {
            guard let paired = encoded as? NSDictionary,
                  let fields = AuthenticationArchive.unpairFields(paired),
                  let decoded = URLCredential(archive: fields)
            else { return nil }
            proposed = decoded
        }
        var decodedError: NSError?
        if let encoded = archive["error"] {
            guard let fields = encoded as? NSDictionary,
                  let decoded = AuthenticationArchive.decodeError(fields)
            else { return nil }
            decodedError = decoded
        }
        let decodedResponse = archive["response"] as? URLResponse
        let expectedCount = 4 + (proposed == nil ? 0 : 1) + (decodedError == nil ? 0 : 1)
            + (decodedResponse == nil ? 0 : 1)
        guard archive.count == expectedCount else { return nil }
        self.space = space
        credential = proposed
        failureCount = count
        response = decodedResponse
        failure = decodedError
        challengeSender = nil
        super.init()
    }

    // docs/spec/Foundation/URLCredential.md, U-H6.
    open class var supportsSecureCoding: Bool { true }

    open func encode(with coder: NSCoder) {
        let archive = AuthenticationArchive.Builder()
        guard let fields = space.archiveFields(archive)
        else { nashiUnimplemented("URLAuthenticationChallenge.encode(with:)") }
        var archivedError: NSDictionary?
        if let failure {
            guard let fields = archive.errorFields(failure as NSError)
            else { nashiUnimplemented("URLAuthenticationChallenge.encode(with:)") }
            archivedError = fields
        }
        var entries: [(String, Any)] = []
        if credential != nil, let archivedError {
            entries.append(("error", archivedError))
        }
        entries.append(("_version", archive.number(3)))
        entries.append(("space", archive.pairedFields(fields)))
        if let credential {
            entries.append(("proposed", archive.pairedFields(credential.archiveFields(archive))))
        }
        entries.append(("count", archive.number(failureCount)))
        if credential == nil, let archivedError {
            entries.append(("error", archivedError))
        }
        if let response {
            entries.append(("response", response))
        }
        entries.append(("_kind", archive.string("auth_challenge")))
        archive.encode(archive.dictionary(entries), forKey: AuthenticationArchive.challengeKey, with: coder)
    }

    open var protectionSpace: URLProtectionSpace { space }
    open var proposedCredential: URLCredential? { credential }
    open var previousFailureCount: Int { failureCount }
    open var failureResponse: URLResponse? { response }
    open var error: (any Error)? { failure }
    open var sender: (any URLAuthenticationChallengeSender)? { challengeSender }
}

extension URLAuthenticationChallenge: @unchecked Sendable {}
