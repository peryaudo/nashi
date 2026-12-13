// SPDX-License-Identifier: Apache-2.0
// The initializers and properties of NSURLComponents, declared from
// https://developer.apple.com/documentation/foundation/nsurlcomponents and its member pages
// (docs/spec/Foundation/URLComponents.md, T4, U31 and A31).

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension NSURLComponents {
    // Only the concrete class allocated by the Objective-C head has component storage (N10).
    private func concrete(_ member: String = #function) -> _NSSwiftURLComponents {
        guard let object = self as? _NSSwiftURLComponents else {
            nashiUnimplemented("NSURLComponents.\(member)")
        }
        return object
    }

    private convenience init?(parsed: URLComponents?) {
        guard let parsed else { return nil }
        self.init()
        concrete().set(\.self, parsed)
    }

    public convenience init?(string URLString: String) {
        self.init(parsed: URLComponents(string: URLString))
    }

    public convenience init?(string URLString: String, encodingInvalidCharacters: Bool) {
        self.init(parsed: URLComponents(string: URLString, encodingInvalidCharacters: encodingInvalidCharacters))
    }

    public convenience init?(url: URL, resolvingAgainstBaseURL resolve: Bool) {
        self.init(parsed: URLComponents(url: url, resolvingAgainstBaseURL: resolve))
    }

    public convenience init?(URL url: URL, resolvingAgainstBaseURL resolve: Bool) {
        self.init(url: url, resolvingAgainstBaseURL: resolve)
    }

    public var string: String? {
        concrete().components.string
    }

    public var url: URL? {
        concrete().components.url
    }

    public func url(relativeTo baseURL: URL?) -> URL? {
        concrete().components.url(relativeTo: baseURL)
    }

    public var fragment: String? {
        get { concrete().components.fragment }
        set { concrete().set(\.fragment, newValue) }
    }

    public var host: String? {
        get { concrete().components.host }
        set { concrete().set(\.host, newValue) }
    }

    public var encodedHost: String? {
        get { concrete().components.encodedHost }
        set { concrete().set(\.encodedHost, newValue) }
    }

    public var password: String? {
        get { concrete().components.password }
        set { concrete().set(\.password, newValue) }
    }

    public var path: String? {
        get { concrete().components.path }
        set { concrete().set(\.path, newValue ?? "") }
    }

    public var port: NSNumber? {
        get { concrete().components.port.map { NSNumber(value: $0) } }
        set { concrete().set(\.port, newValue?.intValue) }
    }

    public var query: String? {
        get { concrete().components.query }
        set { concrete().set(\.query, newValue) }
    }

    public var queryItems: [URLQueryItem]? {
        get { concrete().components.queryItems }
        set { concrete().set(\.queryItems, newValue) }
    }

    public var scheme: String? {
        get { concrete().components.scheme }
        set { concrete().set(\.scheme, newValue) }
    }

    public var user: String? {
        get { concrete().components.user }
        set { concrete().set(\.user, newValue) }
    }

    public var percentEncodedFragment: String? {
        get { concrete().components.percentEncodedFragment }
        set { concrete().set(\.percentEncodedFragment, newValue) }
    }

    @available(iOS, deprecated: 27.3)
    @available(macOS, deprecated: 27.3)
    @available(tvOS, deprecated: 27.3)
    @available(watchOS, deprecated: 27.3)
    @available(visionOS, deprecated: 27.3)
    @available(macCatalyst, deprecated: 27.3)
    public var percentEncodedHost: String? {
        get { concrete().components.percentEncodedHost }
        set { concrete().set(\.percentEncodedHost, newValue) }
    }

    public var percentEncodedPassword: String? {
        get { concrete().components.percentEncodedPassword }
        set { concrete().set(\.percentEncodedPassword, newValue) }
    }

    public var percentEncodedPath: String? {
        get { concrete().components.percentEncodedPath }
        set { concrete().set(\.percentEncodedPath, newValue ?? "") }
    }

    public var percentEncodedQuery: String? {
        get { concrete().components.percentEncodedQuery }
        set { concrete().set(\.percentEncodedQuery, newValue) }
    }

    public var percentEncodedUser: String? {
        get { concrete().components.percentEncodedUser }
        set { concrete().set(\.percentEncodedUser, newValue) }
    }

    public var percentEncodedQueryItems: [URLQueryItem]? {
        get { concrete().components.percentEncodedQueryItems }
        set { concrete().set(\.percentEncodedQueryItems, newValue) }
    }

    // Take the indices and their string from the same snapshot.
    private func range(_ path: KeyPath<URLComponents, Range<String.Index>?>, member: String = #function) -> NSRange {
        let snapshot = concrete(member).components
        guard let text = snapshot.string, let bounds = snapshot[keyPath: path] else {
            return NSRange(location: NSNotFound, length: 0)
        }
        let start = bounds.lowerBound.utf16Offset(in: text)
        return NSRange(location: start, length: bounds.upperBound.utf16Offset(in: text) - start)
    }

    public var rangeOfFragment: NSRange {
        range(\.rangeOfFragment)
    }

    public var rangeOfHost: NSRange {
        range(\.rangeOfHost)
    }

    public var rangeOfPassword: NSRange {
        range(\.rangeOfPassword)
    }

    public var rangeOfPath: NSRange {
        range(\.rangeOfPath)
    }

    public var rangeOfPort: NSRange {
        range(\.rangeOfPort)
    }

    public var rangeOfQuery: NSRange {
        range(\.rangeOfQuery)
    }

    public var rangeOfScheme: NSRange {
        range(\.rangeOfScheme)
    }

    public var rangeOfUser: NSRange {
        range(\.rangeOfUser)
    }
}
