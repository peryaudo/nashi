// SPDX-License-Identifier: Apache-2.0
// Apple documentation and oracle observations are indexed in docs/spec/Foundation/HTTPCookie.md.
import CNashiPSL
import ObjectiveC
import FoundationEssentials
import Glibc

public struct HTTPCookiePropertyKey: RawRepresentable, Hashable, Sendable {
    public init(_ rawValue: String) { self.init(rawValue: rawValue) }
    public init(rawValue: String) { self.rawValue = rawValue }
    public let rawValue: String

    public static let comment = Self("Comment")
    public static let commentURL = Self("CommentURL")
    public static let discard = Self("Discard")
    public static let domain = Self("Domain")
    public static let expires = Self("Expires")
    public static let maximumAge = Self("Max-Age")
    public static let name = Self("Name")
    public static let originURL = Self("OriginURL")
    public static let path = Self("Path")
    public static let port = Self("Port")
    @available(iOS 13.0, *)
    public static let sameSitePolicy = Self("SameSite")
    public static let secure = Self("Secure")
    public static let value = Self("Value")
    public static let version = Self("Version")
    @available(iOS 18.2, *)
    public static let setByJavaScript = Self("SetInJavaScript")

    fileprivate static let httpOnly = Self("HttpOnly")
    fileprivate static let created = Self("Created")
}

public struct HTTPCookieStringPolicy: RawRepresentable, Hashable, Sendable {
    public init(rawValue: String) { self.rawValue = rawValue }
    public let rawValue: String

    @available(iOS 13.0, *)
    public static let sameSiteStrict = Self(rawValue: "strict")
    @available(iOS 13.0, *)
    public static let sameSiteLax = Self(rawValue: "lax")
}

@objc(NSHTTPCookie)
open class HTTPCookie: NSObject {
    private static let maximumLifetime: TimeInterval = 400 * 24 * 60 * 60

    private let attributes: [HTTPCookiePropertyKey: Any]
    private let expiration: Date?
    private let ports: [NSNumber]?
    fileprivate let creationTime: TimeInterval

    @objc(initWithProperties:)
    internal convenience init?(objectiveCProperties: [String: Any]) {
        self.init(properties: Dictionary(uniqueKeysWithValues: objectiveCProperties.map {
            (HTTPCookiePropertyKey($0.key), $0.value)
        }))
    }

    public init?(properties: [HTTPCookiePropertyKey: Any]) {
        precondition(!(properties[.commentURL] is URL), "HTTPCookie commentURL must be a string")
        guard let name = properties[.name] as? String, !name.isEmpty, !name.contains(where: \.isNewline),
              let value = properties[.value] as? String, !value.contains(where: \.isNewline),
              let path = properties[.path] as? String else { return nil }

        let origin = (properties[.originURL] as? URL)
            ?? (properties[.originURL] as? String).flatMap { URL(string: $0) }
        guard let domain = (properties[.domain] as? String) ?? origin?.host else { return nil }
        let lowerDomain = domain.lowercased()
        let now = RunLoopClock.now().seconds
        let created = (properties[.created] as? NSNumber)?.doubleValue ?? now
        creationTime = created.isFinite ? created : now

        var result: [HTTPCookiePropertyKey: Any] = [
            .name: name, .value: value, .domain: lowerDomain.hasSuffix(".") ? String(lowerDomain.dropLast()) : lowerDomain,
            .path: path.isEmpty ? "/" : path, .created: NSNumber(value: creationTime)
        ]

        for key: HTTPCookiePropertyKey in [.comment, .commentURL, .setByJavaScript] {
            result[key] = properties[key] as? String
        }
        for key: HTTPCookiePropertyKey in [.secure, .httpOnly] where properties[key] != nil {
            result[key] = "TRUE"
        }
        if let rawVersion = properties[.version] {
            result[.version] = String(Self.integer(rawVersion))
        }

        let sameSite = (properties[.sameSitePolicy] as? String)?.lowercased()
        if sameSite == "lax" || sameSite == "strict" {
            result[.sameSitePolicy] = sameSite
        }

        if let values = properties[.port] as? NSArray {
            ports = values.compactMap { $0 as? NSNumber }
        } else {
            ports = (properties[.port] as? String).map { [NSNumber(value: Self.integer($0))] }
        }

        let ceiling = Date(timeIntervalSinceReferenceDate: now + Self.maximumLifetime)
        let expiry: Date?
        if let age = properties[.maximumAge] {
            expiry = properties[.discard] == nil
                ? min(Date(timeIntervalSinceReferenceDate: creationTime + Double(Self.integer(age))), ceiling) : nil
        } else if let date = properties[.expires] as? Date, date.timeIntervalSinceReferenceDate.isFinite {
            expiry = min(date, ceiling)
        } else {
            expiry = nil
        }
        expiration = expiry
        let discard = (properties[.discard] as? String).map { $0.uppercased() != "FALSE" || expiry == nil }
            ?? (expiry == nil)
        if discard {
            result[.discard] = "TRUE"
        } else if properties[.discard] != nil {
            result[.discard] = "FALSE"
        }
        if let expiry { result[.expires] = expiry }
        attributes = result
        super.init()
    }

    private static func integer(_ value: Any) -> Int {
        if let integer = value as? Int { return integer }
        return (value as? String).map { NSString(string: $0).integerValue } ?? 0
    }

    @objc(cookiesWithResponseHeaderFields:forURL:)
    open class func cookies(withResponseHeaderFields headerFields: [String: String], for URL: URL) -> [HTTPCookie] {
        guard let field = headerFields["Set-Cookie"],
              let host = URL.isFileURL ? ".^filecookies^" : URL.host else { return [] }
        let defaultPath = URL.path.lastIndex(of: "/").map { String(URL.path[..<$0]) } ?? ""
        // A comma followed by a name/value pair starts a new cookie. Other commas may belong
        // to an attribute such as Expires or to a quoted string.
        var fields: [Substring] = []
        var start = field.startIndex
        var precedingComma: String.Index?
        var quoted = false
        for index in field.indices {
            switch field[index] {
            case "\"": quoted.toggle()
            case "," where !quoted: precedingComma = index
            case ";" where !quoted: precedingComma = nil
            case "=" where !quoted:
                if let comma = precedingComma {
                    fields.append(field[start..<comma])
                    start = field.index(after: comma)
                    precedingComma = nil
                }
            default: break
            }
        }
        fields.append(field[start...])

        return fields.compactMap { field in
            let parts = field.split(separator: ";", omittingEmptySubsequences: false)
            guard let first = parts.first else { return nil }
            let pair = Self.headerPair(first)
            guard let value = pair.1 else { return nil }
            var properties: [HTTPCookiePropertyKey: Any] = [
                .name: pair.0, .value: value, .domain: host, .path: defaultPath
            ]
            for part in parts.dropFirst() {
                let (name, value) = Self.headerPair(part)
                switch name.lowercased() {
                case "domain":
                    if let value, !value.isEmpty {
                        properties[.domain] = value.hasPrefix(".") ? value : "." + value
                    }
                case "path": properties[.path] = value
                case "secure": properties[.secure] = "TRUE"
                case "httponly": properties[.httpOnly] = "TRUE"
                case "max-age": properties[.maximumAge] = value
                case "expires": properties[.expires] = value.flatMap(Self.headerDate)
                case "samesite": properties[.sameSitePolicy] = value
                case "version": properties[.version] = value
                case "comment": properties[.comment] = value
                case "commenturl": properties[.commentURL] = value
                case "port": properties[.port] = value ?? ""
                case "discard": properties[.discard] = value ?? "TRUE"
                default: break
                }
            }
            return HTTPCookie(properties: properties)
        }
    }

    private static func headerPair(_ field: Substring) -> (String, String?) {
        let parts = field.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
        let name = parts.first.map { NSString(string: String($0)).trimmingCharacters(in: .whitespaces) } ?? ""
        return (name, parts.count == 2 ? NSString(string: String(parts[1])).trimmingCharacters(in: .whitespaces) : nil)
    }

    private static func headerDate(_ text: String) -> Date? {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        for format in ["EEE, dd MMM yyyy HH:mm:ss zzz", "EEEE, dd-MMM-yy HH:mm:ss zzz", "EEE MMM d HH:mm:ss yyyy"] {
            formatter.dateFormat = format
            if let date = formatter.date(from: text) { return date }
        }
        return nil
    }

    @objc(requestHeaderFieldsWithCookies:)
    open class func requestHeaderFields(with cookies: [HTTPCookie]) -> [String: String] {
        guard !cookies.isEmpty else { return [:] }
        return ["Cookie": cookies.map { "\($0.name)=\($0.value)" }.joined(separator: "; ")]
    }

    open var properties: [HTTPCookiePropertyKey: Any]? {
        var result = attributes
        if let ports { result[.port] = NSMutableArray(array: ports) }
        return result
    }

    @objc open var version: Int { Self.integer(attributes[.version] ?? 0) }
    @objc open var name: String { attributes[.name] as! String }
    @objc open var value: String { attributes[.value] as! String }
    @objc open var expiresDate: Date? { expiration }
    @objc open var isSessionOnly: Bool { attributes[.discard] as? String == "TRUE" }
    @objc open var domain: String { attributes[.domain] as! String }
    @objc open var path: String { attributes[.path] as! String }
    @objc open var isSecure: Bool { attributes[.secure] != nil }
    @objc open var isHTTPOnly: Bool { attributes[.httpOnly] != nil }
    @objc open var comment: String? { attributes[.comment] as? String }
    @objc open var commentURL: URL? { (attributes[.commentURL] as? String).flatMap { URL(string: $0) } }
    @objc open var portList: [NSNumber]? { ports }

    @available(iOS 13.0, *)
    open var sameSitePolicy: HTTPCookieStringPolicy? {
        (attributes[.sameSitePolicy] as? String).map(HTTPCookieStringPolicy.init(rawValue:))
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? HTTPCookie else { return false }
        return self === other || (
            identity == other.identity && value == other.value && version == other.version
                && expiresDate == other.expiresDate && isSessionOnly == other.isSessionOnly
                && isSecure == other.isSecure && isHTTPOnly == other.isHTTPOnly
                && comment == other.comment && commentURL == other.commentURL
                && portList == other.portList && sameSitePolicy == other.sameSitePolicy
        )
    }

    open override var hash: Int {
        var hasher = Hasher()
        hasher.combine(identity)
        hasher.combine(value)
        return hasher.finalize()
    }

    open override var description: String {
        "<NSHTTPCookie \(name)=\(value); domain=\(domain); path=\(path)>"
    }

    fileprivate struct Identity: Hashable {
        let name: String
        let domain: String
        let path: String
    }

    fileprivate var identity: Identity { Identity(name: name, domain: domain, path: path) }
}

extension HTTPCookie: @unchecked Sendable {}

extension HTTPCookie {
    @frozen
    public enum AcceptPolicy: UInt, Sendable, BitwiseCopyable {
        case always = 0
        case never = 1
        case onlyFromMainDocumentDomain = 2
    }
}

@objc(NSHTTPCookieStorage)
open class HTTPCookieStorage: NSObject {
    private static let defaultStorage = HTTPCookieStorage()
    private let lock = NSLock()
    private var stored: [Entry] = []
    private var acceptPolicy: HTTPCookie.AcceptPolicy = .onlyFromMainDocumentDomain

    private struct Entry {
        let identity: HTTPCookie.Identity
        let cookie: HTTPCookie
        let expiration: Date?
        let creationTime: TimeInterval

        init(_ cookie: HTTPCookie) {
            identity = cookie.identity
            self.cookie = cookie
            expiration = cookie.expiresDate
            creationTime = cookie.creationTime
        }

        func hasExpired(at now: Date) -> Bool {
            expiration.map { $0 <= now } ?? false
        }
    }

    @objc open class var shared: HTTPCookieStorage { defaultStorage }

    @objc open var cookies: [HTTPCookie]? {
        let now = Date(timeIntervalSinceReferenceDate: RunLoopClock.now().seconds)
        return lock.withLock {
            stored.removeAll { $0.hasExpired(at: now) }
            return stored.map(\.cookie)
        }
    }

    private func store(_ entries: [Entry], now: Date) {
        for entry in entries {
            let index = stored.firstIndex { $0.identity == entry.identity }
            if entry.hasExpired(at: now) {
                if let index { stored.remove(at: index) }
            } else if let index {
                stored[index] = entry
            } else {
                stored.append(entry)
            }
        }
    }

    private func postMutation() {
        NotificationCenter.default.post(name: .NSHTTPCookieManagerCookiesChanged, object: self)
    }

    private func notifyMutation() {
        RunLoop.current.perform { self.postMutation() }
    }

    @objc(setCookie:)
    open func setCookie(_ cookie: HTTPCookie) {
        let entry = Entry(cookie)
        let now = Date(timeIntervalSinceReferenceDate: RunLoopClock.now().seconds)
        lock.withLock { store([entry], now: now) }
        notifyMutation()
    }

    @objc(deleteCookie:)
    open func deleteCookie(_ cookie: HTTPCookie) {
        let identity = cookie.identity
        lock.withLock { stored.removeAll { $0.identity == identity } }
        notifyMutation()
    }

    @objc(removeCookiesSinceDate:)
    open func removeCookies(since date: Date) {
        let cutoff = date.timeIntervalSinceReferenceDate
        lock.withLock { stored.removeAll { $0.creationTime.rounded(.down) >= cutoff } }
        notifyMutation()
    }

    private static func matches(host: String, domain: String) -> Bool {
        if domain.hasPrefix(".") {
            return host == domain.dropFirst() || host.hasSuffix(domain)
        }
        return host == domain
    }

    @objc(cookiesForURL:)
    open func cookies(for URL: URL) -> [HTTPCookie]? {
        guard let host = (URL.isFileURL ? ".^filecookies^" : URL.host)?.lowercased() else { return [] }
        let requestPath = URL.path.isEmpty ? "/" : URL.path
        let scheme = URL.scheme?.lowercased()
        let port = URL.port ?? (scheme == "https" ? 443 : 80)
        let applicable = (cookies ?? []).filter { cookie in
            let path = cookie.path
            return Self.matches(host: host, domain: cookie.domain)
                && (requestPath == path || requestPath.hasPrefix(path.hasSuffix("/") ? path : path + "/"))
                && (!cookie.isSecure || scheme == "https")
                && (cookie.portList?.contains { $0.intValue == port } ?? true)
        }
        return applicable.sorted { lhs, rhs in
            if lhs.path.utf8.count != rhs.path.utf8.count { return lhs.path.utf8.count > rhs.path.utf8.count }
            if lhs.domain.hasPrefix(".") != rhs.domain.hasPrefix(".") { return lhs.domain.hasPrefix(".") }
            return lhs.portList != nil && rhs.portList == nil
        }
    }

    private static func mappedIPv4Address(_ host: String) -> UInt32? {
        var address = in6_addr()
        guard inet_pton(AF_INET6, host, &address) == 1 else { return nil }
        return withUnsafeBytes(of: address) { bytes in
            guard bytes.prefix(10).allSatisfy({ $0 == 0 }), bytes[10] == 0xff, bytes[11] == 0xff else {
                return nil
            }
            return bytes.loadUnaligned(fromByteOffset: 12, as: UInt32.self)
        }
    }

    private static func matchesMainDocument(host documentHost: String, requestHost: String) -> Bool {
        if documentHost == requestHost { return true }
        guard !requestHost.isEmpty else { return false }
        if requestHost.contains(":") {
            guard let requestAddress = mappedIPv4Address(requestHost) else { return false }
            return mappedIPv4Address(documentHost) == requestAddress
        }
        let site = requestHost.withCString { host in
            psl_registrable_domain(psl_builtin(), host).map { String(cString: $0) }
        }
        if let site { return documentHost.hasSuffix(site) }
        return !requestHost.contains(".") && documentHost.hasSuffix(requestHost)
    }

    @objc(setCookies:forURL:mainDocumentURL:)
    open func setCookies(_ cookies: [HTTPCookie], for URL: URL?, mainDocumentURL: URL?) {
        guard !cookies.isEmpty else { return }
        let entries = cookies.map(Entry.init)
        let host = (URL?.isFileURL == true ? ".^filecookies^" : URL?.host)?.lowercased()
        let documentHost = mainDocumentURL?.host?.lowercased()
        let now = Date(timeIntervalSinceReferenceDate: RunLoopClock.now().seconds)
        let accepted = lock.withLock {
            guard acceptPolicy != .never else { return [Entry]() }
            precondition(acceptPolicy != .always || URL != nil, "HTTPCookieStorage requires a request URL")
            guard let host else { return [Entry]() }
            if acceptPolicy == .onlyFromMainDocumentDomain, let documentHost,
               !Self.matchesMainDocument(host: documentHost, requestHost: host) { return [Entry]() }
            let accepted = entries.filter { Self.matches(host: host, domain: $0.identity.domain) }
            store(accepted, now: now)
            return accepted
        }
        guard !accepted.isEmpty else { return }
        for _ in accepted.dropLast() { postMutation() }
        notifyMutation()
    }

    @objc(sortedCookiesUsingDescriptors:)
    open func sortedCookies(using sortOrder: [NSSortDescriptor]) -> [HTTPCookie] {
        (cookies ?? []).sorted { lhs, rhs in
            for descriptor in sortOrder {
                let comparison = descriptor.compare(lhs, to: rhs)
                if comparison != .orderedSame { return comparison == .orderedAscending }
            }
            return false
        }
    }

    open var cookieAcceptPolicy: HTTPCookie.AcceptPolicy {
        get { lock.withLock { acceptPolicy } }
        set { lock.withLock { acceptPolicy = newValue } }
    }
}

extension HTTPCookieStorage: @unchecked Sendable {}

extension NSNotification.Name {
    public static let NSHTTPCookieManagerCookiesChanged = Self("NSHTTPCookieManagerCookiesChangedNotification")

    @available(iOS, introduced: 2.0, deprecated: 9.0)
    public static let NSHTTPCookieManagerAcceptPolicyChanged = Self("com.apple.Foundation.NSHTTPCookieManagerAcceptPolicyChanged")
}
