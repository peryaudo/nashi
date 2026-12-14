// SPDX-License-Identifier: Apache-2.0
// The declarations of the area Foundation/URLCredential (docs/spec/Foundation/URLCredential.md),
// from https://developer.apple.com/documentation/foundation/urlcredential,
// https://developer.apple.com/documentation/foundation/urlprotectionspace,
// https://developer.apple.com/documentation/foundation/urlauthenticationchallenge,
// https://developer.apple.com/documentation/foundation/urlauthenticationchallengesender and the
// pages of their members. The Objective-C names are the ones those pages give for Objective-C.
// URLCredential.init(trust:), init(forTrust:), init(identity:certificates:persistence:), identity
// and URLProtectionSpace.serverTrust are in api-docs but not declared: their types SecTrust and
// SecIdentity belong to the Security framework, which Nashi lacks (docs/known-gaps.md).

import ObjectiveC
import FoundationEssentials

// Version 3 keyed dictionaries observed in docs/spec/Foundation/URLCredential.md.
private enum AuthenticationArchive {
    static let credentialKey = "__nsurlcredential_proto_plist"
    static let spaceKey = "__nsurlprotectionspace_proto_plist"
    static let challengeKey = "__nsurlauthenticationchallenge_proto_plist"

    static func fields(_ coder: NSCoder, key: String, kind: String) -> NSDictionary? {
        let classes: [AnyClass] = [NSDictionary.self, NSString.self, NSNumber.self]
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

    static func unsignedInteger(_ value: Any?) -> UInt? {
        guard let number = value as? NSNumber, !number.isBoolean else { return nil }
        switch number.contents {
        case .integer(let value): return UInt(exactly: value)
        case .unsigned(let value): return UInt(exactly: value)
        case .float, .double: return nil
        }
    }

    final class Builder {
        private var numbers: [UInt: NSNumber] = [:]
        private var strings: [String: NSString] = [:]
        private var dictionaryOrder: [ObjectIdentifier: [NSString]] = [:]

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

        func nestedSpace(_ fields: [(String, Any)]) -> NSMutableDictionary {
            var keys: [(String, Any)] = []
            var values: [(String, Any)] = []
            for (index, field) in fields.enumerated() {
                let slot = "ix\(index)"
                keys.append((slot, dictionary([("kind", number(2031619)), ("valu", string(field.0))])))
                values.append((slot, dictionary([
                    ("kind", number(field.1 is NSNumber ? 1966083 : 2031619)), ("valu", field.1),
                ])))
            }
            let count = ("count", number(fields.count))
            // The paired dictionaries traverse the same indexed slots.
            let order = [0, 3, 6, -1, 2, 5, 1, 4]
            func ordered(_ entries: [(String, Any)]) -> NSMutableDictionary {
                dictionary(order.compactMap { index in
                    if index == -1 { return count }
                    return index < entries.count ? entries[index] : nil
                })
            }
            return dictionary([("keys", ordered(keys)), ("vals", ordered(values))])
        }
    }

    static func spaceFields(_ nested: NSDictionary) -> NSDictionary? {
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

    public required init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding else { return nil }
        if coder.containsValue(forKey: AuthenticationArchive.credentialKey) {
            guard let fields = AuthenticationArchive.fields(coder, key: AuthenticationArchive.credentialKey,
                                                            kind: "credential"),
                  AuthenticationArchive.integer(fields["credKind"]) == 0,
                  let username = fields["username"] as? String,
                  let secret = fields["password"] as? String,
                  let code = AuthenticationArchive.unsignedInteger(fields["persistence"]),
                  let duration = Persistence(rawValue: code &- 1)
            else { return nil }
            self.username = username
            self.secret = secret
            storageDuration = duration
            super.init()
            return
        }
        guard let username = coder.decodeObject(of: NSString.self, forKey: "user") as String?,
              let secret = coder.decodeObject(of: NSString.self, forKey: "password") as String?,
              let duration = Persistence(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "persistence")))
        else { return nil }
        self.username = username
        self.secret = secret
        storageDuration = duration
        super.init()
    }

    open class var supportsSecureCoding: Bool { true }

    open func encode(with coder: NSCoder) {
        let archive = AuthenticationArchive.Builder()
        let fields = archive.dictionary([
            ("persistence", archive.number(storageDuration.rawValue &+ 1)),
            ("username", NSString(string: username)), ("_version", archive.number(3)),
            ("password", NSString(string: secret)), ("credKind", archive.number(0)),
            ("_kind", archive.string("credential")),
        ])
        archive.encode(fields, forKey: AuthenticationArchive.credentialKey, with: coder)
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    open var user: String? { username }
    open var password: String? { secret }
    open var hasPassword: Bool { true }
    open var persistence: URLCredential.Persistence { storageDuration }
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
        if fields.proxy {
            return [port, version, host, typeField, scheme, kind]
        }
        var entries: [(String, Any)] = [port, scheme, version, kind, host]
        if let realm = fields.realm { entries.append(("realm", NSString(string: realm))) }
        entries.append(typeField)
        return entries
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
        guard coder.allowsKeyedCoding else { return nil }
        if coder.containsValue(forKey: AuthenticationArchive.spaceKey) {
            guard let archive = AuthenticationArchive.fields(coder, key: AuthenticationArchive.spaceKey,
                                                             kind: "protection_space"),
                  let fields = Self.decodeFields(archive)
            else { return nil }
            self.fields = fields
            super.init()
            return
        }
        guard let host = coder.decodeObject(of: NSString.self, forKey: "host") as String?,
              let scheme = coder.decodeObject(of: NSString.self, forKey: "protocol") as String?,
              let method = coder.decodeObject(of: NSString.self, forKey: "authenticationMethod") as String?
        else { return nil }
        fields = Fields(host: host, port: coder.decodeInteger(forKey: "port"), scheme: scheme,
                        realm: coder.decodeObject(of: NSString.self, forKey: "realm") as String?,
                        method: method, proxy: coder.decodeBool(forKey: "proxy"))
        super.init()
    }

    open class var supportsSecureCoding: Bool { true }

    open func encode(with coder: NSCoder) {
        let archive = AuthenticationArchive.Builder()
        if let entries = archiveFields(archive) {
            archive.encode(archive.dictionary(entries), forKey: AuthenticationArchive.spaceKey, with: coder)
            return
        }
        coder.encode(fields.host, forKey: "host")
        coder.encode(fields.port, forKey: "port")
        coder.encode(fields.scheme, forKey: "protocol")
        coder.encode(fields.realm, forKey: "realm")
        coder.encode(fields.method, forKey: "authenticationMethod")
        coder.encode(fields.proxy, forKey: "proxy")
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    open var authenticationMethod: String { fields.method }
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

public var NSURLAuthenticationMethodDefault: String { "NSURLAuthenticationMethodDefault" }

public var NSURLAuthenticationMethodHTTPBasic: String { "NSURLAuthenticationMethodHTTPBasic" }

public var NSURLAuthenticationMethodHTTPDigest: String { "NSURLAuthenticationMethodHTTPDigest" }

public var NSURLAuthenticationMethodHTMLForm: String { "NSURLAuthenticationMethodHTMLForm" }

public var NSURLAuthenticationMethodNegotiate: String { "NSURLAuthenticationMethodNegotiate" }

public var NSURLAuthenticationMethodNTLM: String { "NSURLAuthenticationMethodNTLM" }

@available(iOS 3.0, *)
public var NSURLAuthenticationMethodClientCertificate: String { "NSURLAuthenticationMethodClientCertificate" }

@available(iOS 3.0, *)
public var NSURLAuthenticationMethodServerTrust: String { "NSURLAuthenticationMethodServerTrust" }

public var NSURLProtectionSpaceHTTP: String { "http" }

public var NSURLProtectionSpaceHTTPS: String { "https" }

private let ftpProtectionSpaceScheme = "ftp"

@available(iOS, introduced: 2.0, deprecated: 18.4)
public var NSURLProtectionSpaceFTP: String { ftpProtectionSpaceScheme }

public var NSURLProtectionSpaceHTTPProxy: String { "http" }

public var NSURLProtectionSpaceHTTPSProxy: String { "https" }

@available(iOS, introduced: 2.0, deprecated: 18.4)
public var NSURLProtectionSpaceFTPProxy: String { ftpProtectionSpaceScheme }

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
        guard coder.allowsKeyedCoding else { return nil }
        if coder.containsValue(forKey: AuthenticationArchive.challengeKey) {
            guard let archive = AuthenticationArchive.fields(coder, key: AuthenticationArchive.challengeKey,
                                                             kind: "auth_challenge"),
                  archive.count == 4,
                  let encodedSpace = archive["space"] as? NSDictionary,
                  let spaceFields = AuthenticationArchive.spaceFields(encodedSpace),
                  let space = URLProtectionSpace(archive: spaceFields),
                  let count = AuthenticationArchive.integer(archive["count"])
            else { return nil }
            self.space = space
            credential = nil
            failureCount = count
            response = nil
            failure = nil
            challengeSender = nil
            super.init()
            return
        }
        guard let space = coder.decodeObject(of: URLProtectionSpace.self, forKey: "protectionSpace")
        else { return nil }
        self.space = space
        credential = coder.decodeObject(of: URLCredential.self, forKey: "proposedCredential")
        failureCount = coder.decodeInteger(forKey: "previousFailureCount")
        response = coder.decodeObject(of: URLResponse.self, forKey: "failureResponse")
        failure = coder.decodeObject(of: NSError.self, forKey: "error")
        challengeSender = nil
        super.init()
    }

    open class var supportsSecureCoding: Bool { true }

    open func encode(with coder: NSCoder) {
        let archive = AuthenticationArchive.Builder()
        if credential == nil, response == nil, failure == nil, let fields = space.archiveFields(archive) {
            let entries = archive.dictionary([
                ("_version", archive.number(3)), ("space", archive.nestedSpace(fields)),
                ("count", archive.number(failureCount)), ("_kind", archive.string("auth_challenge")),
            ])
            archive.encode(entries, forKey: AuthenticationArchive.challengeKey, with: coder)
            return
        }
        coder.encode(space, forKey: "protectionSpace")
        coder.encode(credential, forKey: "proposedCredential")
        coder.encode(failureCount, forKey: "previousFailureCount")
        coder.encode(response, forKey: "failureResponse")
        coder.encode(failure.map { $0 as NSError }, forKey: "error")
    }

    open var protectionSpace: URLProtectionSpace { space }
    open var proposedCredential: URLCredential? { credential }
    open var previousFailureCount: Int { failureCount }
    open var failureResponse: URLResponse? { response }
    open var error: (any Error)? { failure }
    open var sender: (any URLAuthenticationChallengeSender)? { challengeSender }
}

extension URLAuthenticationChallenge: @unchecked Sendable {}
