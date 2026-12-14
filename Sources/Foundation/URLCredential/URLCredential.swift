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
        guard coder.allowsKeyedCoding,
              let username = coder.decodeObject(of: NSString.self, forKey: "user") as String?,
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
        coder.encode(username, forKey: "user")
        coder.encode(secret, forKey: "password")
        coder.encode(Int(bitPattern: storageDuration.rawValue), forKey: "persistence")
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
              let host = coder.decodeObject(of: NSString.self, forKey: "host") as String?,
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
        guard coder.allowsKeyedCoding,
              let space = coder.decodeObject(of: URLProtectionSpace.self, forKey: "protectionSpace")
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
