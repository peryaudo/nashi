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
internal import NashiRuntime

@objc(NSURLCredential)
open class URLCredential: NSObject, NSSecureCoding, NSCopying {
    @objc(initWithUser:password:persistence:)
    public init(user: String, password: String, persistence: URLCredential.Persistence) {
        nashiUnimplemented("URLCredential.init(user:password:persistence:)")
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("URLCredential.init(coder:)")
    }

    open class var supportsSecureCoding: Bool {
        nashiUnimplemented("URLCredential.supportsSecureCoding")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("URLCredential.encode(with:)")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("URLCredential.copy(with:)")
    }

    open var user: String? {
        nashiUnimplemented("URLCredential.user")
    }

    open var password: String? {
        nashiUnimplemented("URLCredential.password")
    }

    open var hasPassword: Bool {
        nashiUnimplemented("URLCredential.hasPassword")
    }

    open var persistence: URLCredential.Persistence {
        nashiUnimplemented("URLCredential.persistence")
    }

    open var certificates: [Any] {
        nashiUnimplemented("URLCredential.certificates")
    }
}

extension URLCredential: @unchecked Sendable {}

extension URLCredential {
    public enum Persistence: RawRepresentable, Hashable, Sendable {
        case none
        case forSession
        case permanent
        @available(iOS 6.0, *)
        case synchronizable

        public init?(rawValue: UInt) {
            nashiUnimplemented("URLCredential.Persistence.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("URLCredential.Persistence.rawValue")
        }

        public static func == (lhs: URLCredential.Persistence, rhs: URLCredential.Persistence) -> Bool {
            nashiUnimplemented("URLCredential.Persistence:Equatable")
        }

        public func hash(into hasher: inout Hasher) {
            nashiUnimplemented("URLCredential.Persistence:Hashable")
        }
    }
}

@objc(NSURLProtectionSpace)
open class URLProtectionSpace: NSObject, NSSecureCoding, NSCopying {
    @objc(initWithHost:port:protocol:realm:authenticationMethod:)
    public init(host: String, port: Int, protocol: String?, realm: String?, authenticationMethod: String?) {
        nashiUnimplemented("URLProtectionSpace.init(host:port:protocol:realm:authenticationMethod:)")
    }

    @objc(initWithProxyHost:port:type:realm:authenticationMethod:)
    public init(proxyHost host: String, port: Int, type: String?, realm: String?, authenticationMethod: String?) {
        nashiUnimplemented("URLProtectionSpace.init(proxyHost:port:type:realm:authenticationMethod:)")
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("URLProtectionSpace.init(coder:)")
    }

    open class var supportsSecureCoding: Bool {
        nashiUnimplemented("URLProtectionSpace.supportsSecureCoding")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("URLProtectionSpace.encode(with:)")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("URLProtectionSpace.copy(with:)")
    }

    open var authenticationMethod: String {
        nashiUnimplemented("URLProtectionSpace.authenticationMethod")
    }

    open var distinguishedNames: [Data]? {
        nashiUnimplemented("URLProtectionSpace.distinguishedNames")
    }

    open var host: String {
        nashiUnimplemented("URLProtectionSpace.host")
    }

    open var port: Int {
        nashiUnimplemented("URLProtectionSpace.port")
    }

    open var `protocol`: String? {
        nashiUnimplemented("URLProtectionSpace.protocol")
    }

    open var proxyType: String? {
        nashiUnimplemented("URLProtectionSpace.proxyType")
    }

    open var realm: String? {
        nashiUnimplemented("URLProtectionSpace.realm")
    }

    open var receivesCredentialSecurely: Bool {
        nashiUnimplemented("URLProtectionSpace.receivesCredentialSecurely")
    }

    open func isProxy() -> Bool {
        nashiUnimplemented("URLProtectionSpace.isProxy()")
    }
}

extension URLProtectionSpace: @unchecked Sendable {}

public var NSURLAuthenticationMethodDefault: String {
    nashiUnimplemented("NSURLAuthenticationMethodDefault")
}

public var NSURLAuthenticationMethodHTTPBasic: String {
    nashiUnimplemented("NSURLAuthenticationMethodHTTPBasic")
}

public var NSURLAuthenticationMethodHTTPDigest: String {
    nashiUnimplemented("NSURLAuthenticationMethodHTTPDigest")
}

public var NSURLAuthenticationMethodHTMLForm: String {
    nashiUnimplemented("NSURLAuthenticationMethodHTMLForm")
}

public var NSURLAuthenticationMethodNegotiate: String {
    nashiUnimplemented("NSURLAuthenticationMethodNegotiate")
}

public var NSURLAuthenticationMethodNTLM: String {
    nashiUnimplemented("NSURLAuthenticationMethodNTLM")
}

@available(iOS 3.0, *)
public var NSURLAuthenticationMethodClientCertificate: String {
    nashiUnimplemented("NSURLAuthenticationMethodClientCertificate")
}

@available(iOS 3.0, *)
public var NSURLAuthenticationMethodServerTrust: String {
    nashiUnimplemented("NSURLAuthenticationMethodServerTrust")
}

public var NSURLProtectionSpaceHTTP: String {
    nashiUnimplemented("NSURLProtectionSpaceHTTP")
}

public var NSURLProtectionSpaceHTTPS: String {
    nashiUnimplemented("NSURLProtectionSpaceHTTPS")
}

@available(iOS, introduced: 2.0, deprecated: 18.4)
public var NSURLProtectionSpaceFTP: String {
    nashiUnimplemented("NSURLProtectionSpaceFTP")
}

public var NSURLProtectionSpaceHTTPProxy: String {
    nashiUnimplemented("NSURLProtectionSpaceHTTPProxy")
}

public var NSURLProtectionSpaceHTTPSProxy: String {
    nashiUnimplemented("NSURLProtectionSpaceHTTPSProxy")
}

@available(iOS, introduced: 2.0, deprecated: 18.4)
public var NSURLProtectionSpaceFTPProxy: String {
    nashiUnimplemented("NSURLProtectionSpaceFTPProxy")
}

public var NSURLProtectionSpaceSOCKSProxy: String {
    nashiUnimplemented("NSURLProtectionSpaceSOCKSProxy")
}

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
    @objc(initWithProtectionSpace:proposedCredential:previousFailureCount:failureResponse:error:sender:)
    public init(protectionSpace space: URLProtectionSpace, proposedCredential credential: URLCredential?,
                previousFailureCount: Int, failureResponse response: URLResponse?, error: (any Error)?,
                sender: any URLAuthenticationChallengeSender) {
        nashiUnimplemented(
            "URLAuthenticationChallenge.init(protectionSpace:proposedCredential:previousFailureCount:failureResponse:error:sender:)")
    }

    @objc(initWithAuthenticationChallenge:sender:)
    public init(authenticationChallenge challenge: URLAuthenticationChallenge,
                sender: any URLAuthenticationChallengeSender) {
        nashiUnimplemented("URLAuthenticationChallenge.init(authenticationChallenge:sender:)")
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("URLAuthenticationChallenge.init(coder:)")
    }

    open class var supportsSecureCoding: Bool {
        nashiUnimplemented("URLAuthenticationChallenge.supportsSecureCoding")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("URLAuthenticationChallenge.encode(with:)")
    }

    open var protectionSpace: URLProtectionSpace {
        nashiUnimplemented("URLAuthenticationChallenge.protectionSpace")
    }

    open var proposedCredential: URLCredential? {
        nashiUnimplemented("URLAuthenticationChallenge.proposedCredential")
    }

    open var previousFailureCount: Int {
        nashiUnimplemented("URLAuthenticationChallenge.previousFailureCount")
    }

    open var failureResponse: URLResponse? {
        nashiUnimplemented("URLAuthenticationChallenge.failureResponse")
    }

    open var error: (any Error)? {
        nashiUnimplemented("URLAuthenticationChallenge.error")
    }

    open var sender: (any URLAuthenticationChallengeSender)? {
        nashiUnimplemented("URLAuthenticationChallenge.sender")
    }
}

extension URLAuthenticationChallenge: @unchecked Sendable {}
