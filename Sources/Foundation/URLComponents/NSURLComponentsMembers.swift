// SPDX-License-Identifier: Apache-2.0
// The initializers and properties of NSURLComponents, declared from
// https://developer.apple.com/documentation/foundation/nsurlcomponents and its member pages
// (docs/spec/Foundation/URLComponents.md, T4). Not implemented yet.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

extension NSURLComponents {
    public convenience init?(string URLString: String) {
        nashiUnimplemented("NSURLComponents.init(string:)")
    }

    public convenience init?(string URLString: String, encodingInvalidCharacters: Bool) {
        nashiUnimplemented("NSURLComponents.init(string:encodingInvalidCharacters:)")
    }

    public convenience init?(url: URL, resolvingAgainstBaseURL resolve: Bool) {
        nashiUnimplemented("NSURLComponents.init(url:resolvingAgainstBaseURL:)")
    }

    public convenience init?(URL url: URL, resolvingAgainstBaseURL resolve: Bool) {
        nashiUnimplemented("NSURLComponents.init(URL:resolvingAgainstBaseURL:)")
    }

    public var string: String? {
        nashiUnimplemented("NSURLComponents.string")
    }

    public var url: URL? {
        nashiUnimplemented("NSURLComponents.url")
    }

    public func url(relativeTo baseURL: URL?) -> URL? {
        nashiUnimplemented("NSURLComponents.url(relativeTo:)")
    }

    public var fragment: String? {
        get { nashiUnimplemented("NSURLComponents.fragment") }
        set { nashiUnimplemented("NSURLComponents.fragment") }
    }

    public var host: String? {
        get { nashiUnimplemented("NSURLComponents.host") }
        set { nashiUnimplemented("NSURLComponents.host") }
    }

    public var encodedHost: String? {
        get { nashiUnimplemented("NSURLComponents.encodedHost") }
        set { nashiUnimplemented("NSURLComponents.encodedHost") }
    }

    public var password: String? {
        get { nashiUnimplemented("NSURLComponents.password") }
        set { nashiUnimplemented("NSURLComponents.password") }
    }

    public var path: String? {
        get { nashiUnimplemented("NSURLComponents.path") }
        set { nashiUnimplemented("NSURLComponents.path") }
    }

    public var port: NSNumber? {
        get { nashiUnimplemented("NSURLComponents.port") }
        set { nashiUnimplemented("NSURLComponents.port") }
    }

    public var query: String? {
        get { nashiUnimplemented("NSURLComponents.query") }
        set { nashiUnimplemented("NSURLComponents.query") }
    }

    public var queryItems: [URLQueryItem]? {
        get { nashiUnimplemented("NSURLComponents.queryItems") }
        set { nashiUnimplemented("NSURLComponents.queryItems") }
    }

    public var scheme: String? {
        get { nashiUnimplemented("NSURLComponents.scheme") }
        set { nashiUnimplemented("NSURLComponents.scheme") }
    }

    public var user: String? {
        get { nashiUnimplemented("NSURLComponents.user") }
        set { nashiUnimplemented("NSURLComponents.user") }
    }

    public var percentEncodedFragment: String? {
        get { nashiUnimplemented("NSURLComponents.percentEncodedFragment") }
        set { nashiUnimplemented("NSURLComponents.percentEncodedFragment") }
    }

    @available(iOS, deprecated: 27.3)
    @available(macOS, deprecated: 27.3)
    @available(tvOS, deprecated: 27.3)
    @available(watchOS, deprecated: 27.3)
    @available(visionOS, deprecated: 27.3)
    @available(macCatalyst, deprecated: 27.3)
    public var percentEncodedHost: String? {
        get { nashiUnimplemented("NSURLComponents.percentEncodedHost") }
        set { nashiUnimplemented("NSURLComponents.percentEncodedHost") }
    }

    public var percentEncodedPassword: String? {
        get { nashiUnimplemented("NSURLComponents.percentEncodedPassword") }
        set { nashiUnimplemented("NSURLComponents.percentEncodedPassword") }
    }

    public var percentEncodedPath: String? {
        get { nashiUnimplemented("NSURLComponents.percentEncodedPath") }
        set { nashiUnimplemented("NSURLComponents.percentEncodedPath") }
    }

    public var percentEncodedQuery: String? {
        get { nashiUnimplemented("NSURLComponents.percentEncodedQuery") }
        set { nashiUnimplemented("NSURLComponents.percentEncodedQuery") }
    }

    public var percentEncodedUser: String? {
        get { nashiUnimplemented("NSURLComponents.percentEncodedUser") }
        set { nashiUnimplemented("NSURLComponents.percentEncodedUser") }
    }

    public var percentEncodedQueryItems: [URLQueryItem]? {
        get { nashiUnimplemented("NSURLComponents.percentEncodedQueryItems") }
        set { nashiUnimplemented("NSURLComponents.percentEncodedQueryItems") }
    }

    public var rangeOfFragment: NSRange {
        nashiUnimplemented("NSURLComponents.rangeOfFragment")
    }

    public var rangeOfHost: NSRange {
        nashiUnimplemented("NSURLComponents.rangeOfHost")
    }

    public var rangeOfPassword: NSRange {
        nashiUnimplemented("NSURLComponents.rangeOfPassword")
    }

    public var rangeOfPath: NSRange {
        nashiUnimplemented("NSURLComponents.rangeOfPath")
    }

    public var rangeOfPort: NSRange {
        nashiUnimplemented("NSURLComponents.rangeOfPort")
    }

    public var rangeOfQuery: NSRange {
        nashiUnimplemented("NSURLComponents.rangeOfQuery")
    }

    public var rangeOfScheme: NSRange {
        nashiUnimplemented("NSURLComponents.rangeOfScheme")
    }

    public var rangeOfUser: NSRange {
        nashiUnimplemented("NSURLComponents.rangeOfUser")
    }
}
