// SPDX-License-Identifier: Apache-2.0
// The declarations of the area Foundation/HTTPCookie (docs/spec/Foundation/HTTPCookie.md), from
// https://developer.apple.com/documentation/foundation/httpcookie,
// https://developer.apple.com/documentation/foundation/httpcookiepropertykey,
// https://developer.apple.com/documentation/foundation/httpcookiestringpolicy,
// https://developer.apple.com/documentation/foundation/httpcookiestorage and the pages of their
// members. The Objective-C names are the ones those pages give for Objective-C.
// HTTPCookieStorage.sortedCookies(using:) is in api-docs but not declared here: its parameter type
// NSSortDescriptor belongs to the area Foundation/NSSortDescriptor (see the memo, "Scope").

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

public struct HTTPCookiePropertyKey: RawRepresentable, Hashable, Sendable {
    public init(_ rawValue: String) {
        nashiUnimplemented("HTTPCookiePropertyKey.init(_:)")
    }

    public init(rawValue: String) {
        nashiUnimplemented("HTTPCookiePropertyKey.init(rawValue:)")
    }

    public var rawValue: String {
        nashiUnimplemented("HTTPCookiePropertyKey.rawValue")
    }

    public static func == (lhs: HTTPCookiePropertyKey, rhs: HTTPCookiePropertyKey) -> Bool {
        nashiUnimplemented("HTTPCookiePropertyKey:Equatable")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("HTTPCookiePropertyKey:Hashable")
    }

    public static var comment: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.comment") }
    public static var commentURL: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.commentURL") }
    public static var discard: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.discard") }
    public static var domain: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.domain") }
    public static var expires: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.expires") }
    public static var maximumAge: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.maximumAge") }
    public static var name: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.name") }
    public static var originURL: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.originURL") }
    public static var path: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.path") }
    public static var port: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.port") }
    @available(iOS 13.0, *)
    public static var sameSitePolicy: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.sameSitePolicy") }
    public static var secure: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.secure") }
    public static var value: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.value") }
    public static var version: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.version") }
    @available(iOS 18.2, *)
    public static var setByJavaScript: HTTPCookiePropertyKey { nashiUnimplemented("HTTPCookiePropertyKey.setByJavaScript") }
}

public struct HTTPCookieStringPolicy: RawRepresentable, Hashable, Sendable {
    public init(rawValue: String) {
        nashiUnimplemented("HTTPCookieStringPolicy.init(rawValue:)")
    }

    public var rawValue: String {
        nashiUnimplemented("HTTPCookieStringPolicy.rawValue")
    }

    public static func == (lhs: HTTPCookieStringPolicy, rhs: HTTPCookieStringPolicy) -> Bool {
        nashiUnimplemented("HTTPCookieStringPolicy:Equatable")
    }

    public func hash(into hasher: inout Hasher) {
        nashiUnimplemented("HTTPCookieStringPolicy:Hashable")
    }

    @available(iOS 13.0, *)
    public static var sameSiteStrict: HTTPCookieStringPolicy { nashiUnimplemented("HTTPCookieStringPolicy.sameSiteStrict") }
    @available(iOS 13.0, *)
    public static var sameSiteLax: HTTPCookieStringPolicy { nashiUnimplemented("HTTPCookieStringPolicy.sameSiteLax") }
}

@objc(NSHTTPCookie)
open class HTTPCookie: NSObject {
    @objc(initWithProperties:)
    public init?(properties: [HTTPCookiePropertyKey: Any]) {
        nashiUnimplemented("HTTPCookie.init(properties:)")
    }

    @objc(cookiesWithResponseHeaderFields:forURL:)
    open class func cookies(withResponseHeaderFields headerFields: [String: String], for URL: URL) -> [HTTPCookie] {
        nashiUnimplemented("HTTPCookie.cookies(withResponseHeaderFields:for:)")
    }

    @objc(requestHeaderFieldsWithCookies:)
    open class func requestHeaderFields(with cookies: [HTTPCookie]) -> [String: String] {
        nashiUnimplemented("HTTPCookie.requestHeaderFields(with:)")
    }

    open var properties: [HTTPCookiePropertyKey: Any]? {
        nashiUnimplemented("HTTPCookie.properties")
    }

    open var version: Int {
        nashiUnimplemented("HTTPCookie.version")
    }

    open var name: String {
        nashiUnimplemented("HTTPCookie.name")
    }

    open var value: String {
        nashiUnimplemented("HTTPCookie.value")
    }

    open var expiresDate: Date? {
        nashiUnimplemented("HTTPCookie.expiresDate")
    }

    open var isSessionOnly: Bool {
        nashiUnimplemented("HTTPCookie.isSessionOnly")
    }

    open var domain: String {
        nashiUnimplemented("HTTPCookie.domain")
    }

    open var path: String {
        nashiUnimplemented("HTTPCookie.path")
    }

    open var isSecure: Bool {
        nashiUnimplemented("HTTPCookie.isSecure")
    }

    open var isHTTPOnly: Bool {
        nashiUnimplemented("HTTPCookie.isHTTPOnly")
    }

    open var comment: String? {
        nashiUnimplemented("HTTPCookie.comment")
    }

    open var commentURL: URL? {
        nashiUnimplemented("HTTPCookie.commentURL")
    }

    open var portList: [NSNumber]? {
        nashiUnimplemented("HTTPCookie.portList")
    }

    @available(iOS 13.0, *)
    open var sameSitePolicy: HTTPCookieStringPolicy? {
        nashiUnimplemented("HTTPCookie.sameSitePolicy")
    }
}

extension HTTPCookie: @unchecked Sendable {}

extension HTTPCookie {
    public enum AcceptPolicy: RawRepresentable, Hashable, Sendable {
        case always
        case never
        case onlyFromMainDocumentDomain

        public init?(rawValue: UInt) {
            nashiUnimplemented("HTTPCookie.AcceptPolicy.init(rawValue:)")
        }

        public var rawValue: UInt {
            nashiUnimplemented("HTTPCookie.AcceptPolicy.rawValue")
        }

        public static func == (lhs: HTTPCookie.AcceptPolicy, rhs: HTTPCookie.AcceptPolicy) -> Bool {
            nashiUnimplemented("HTTPCookie.AcceptPolicy:Equatable")
        }

        public func hash(into hasher: inout Hasher) {
            nashiUnimplemented("HTTPCookie.AcceptPolicy:Hashable")
        }
    }
}

@objc(NSHTTPCookieStorage)
open class HTTPCookieStorage: NSObject {
    open class var shared: HTTPCookieStorage {
        nashiUnimplemented("HTTPCookieStorage.shared")
    }

    open var cookies: [HTTPCookie]? {
        nashiUnimplemented("HTTPCookieStorage.cookies")
    }

    @objc(setCookie:)
    open func setCookie(_ cookie: HTTPCookie) {
        nashiUnimplemented("HTTPCookieStorage.setCookie(_:)")
    }

    @objc(deleteCookie:)
    open func deleteCookie(_ cookie: HTTPCookie) {
        nashiUnimplemented("HTTPCookieStorage.deleteCookie(_:)")
    }

    @objc(removeCookiesSinceDate:)
    open func removeCookies(since date: Date) {
        nashiUnimplemented("HTTPCookieStorage.removeCookies(since:)")
    }

    @objc(cookiesForURL:)
    open func cookies(for URL: URL) -> [HTTPCookie]? {
        nashiUnimplemented("HTTPCookieStorage.cookies(for:)")
    }

    @objc(setCookies:forURL:mainDocumentURL:)
    open func setCookies(_ cookies: [HTTPCookie], for URL: URL?, mainDocumentURL: URL?) {
        nashiUnimplemented("HTTPCookieStorage.setCookies(_:for:mainDocumentURL:)")
    }

    open var cookieAcceptPolicy: HTTPCookie.AcceptPolicy {
        get { nashiUnimplemented("HTTPCookieStorage.cookieAcceptPolicy") }
        set { nashiUnimplemented("HTTPCookieStorage.cookieAcceptPolicy") }
    }
}

extension HTTPCookieStorage: @unchecked Sendable {}

extension NSNotification.Name {
    public static var NSHTTPCookieManagerCookiesChanged: NSNotification.Name {
        nashiUnimplemented("NSNotification.Name.NSHTTPCookieManagerCookiesChanged")
    }

    @available(iOS, introduced: 2.0, deprecated: 9.0)
    public static var NSHTTPCookieManagerAcceptPolicyChanged: NSNotification.Name {
        nashiUnimplemented("NSNotification.Name.NSHTTPCookieManagerAcceptPolicyChanged")
    }
}
