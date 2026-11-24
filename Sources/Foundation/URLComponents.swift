// SPDX-License-Identifier: Apache-2.0
import NashiRuntime

public struct URLComponents: Hashable, Sendable, CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable, Codable {
    public init() { nashiUnimplemented("URLComponents.init()") }

    public init?(string: String) { nashiUnimplemented("URLComponents.init(string:)") }

    public init?(string: String, encodingInvalidCharacters: Bool) {
        nashiUnimplemented("URLComponents.init(string:encodingInvalidCharacters:)")
    }

    public init?(url: URL, resolvingAgainstBaseURL resolve: Bool) {
        nashiUnimplemented("URLComponents.init(url:resolvingAgainstBaseURL:)")
    }

    public var url: URL? { nashiUnimplemented("URLComponents.url") }

    public func url(relativeTo base: URL?) -> URL? { nashiUnimplemented("URLComponents.url(relativeTo:)") }

    public var string: String? { nashiUnimplemented("URLComponents.string") }

    public var scheme: String? {
        get { nashiUnimplemented("URLComponents.scheme") }
        set { nashiUnimplemented("URLComponents.scheme") }
    }

    public var user: String? {
        get { nashiUnimplemented("URLComponents.user") }
        set { nashiUnimplemented("URLComponents.user") }
    }

    public var password: String? {
        get { nashiUnimplemented("URLComponents.password") }
        set { nashiUnimplemented("URLComponents.password") }
    }

    public var host: String? {
        get { nashiUnimplemented("URLComponents.host") }
        set { nashiUnimplemented("URLComponents.host") }
    }

    public var encodedHost: String? {
        get { nashiUnimplemented("URLComponents.encodedHost") }
        set { nashiUnimplemented("URLComponents.encodedHost") }
    }

    public var port: Int? {
        get { nashiUnimplemented("URLComponents.port") }
        set { nashiUnimplemented("URLComponents.port") }
    }

    public var path: String {
        get { nashiUnimplemented("URLComponents.path") }
        set { nashiUnimplemented("URLComponents.path") }
    }

    public var query: String? {
        get { nashiUnimplemented("URLComponents.query") }
        set { nashiUnimplemented("URLComponents.query") }
    }

    public var queryItems: [URLQueryItem]? {
        get { nashiUnimplemented("URLComponents.queryItems") }
        set { nashiUnimplemented("URLComponents.queryItems") }
    }

    public var fragment: String? {
        get { nashiUnimplemented("URLComponents.fragment") }
        set { nashiUnimplemented("URLComponents.fragment") }
    }

    public var percentEncodedUser: String? {
        get { nashiUnimplemented("URLComponents.percentEncodedUser") }
        set { nashiUnimplemented("URLComponents.percentEncodedUser") }
    }

    public var percentEncodedPassword: String? {
        get { nashiUnimplemented("URLComponents.percentEncodedPassword") }
        set { nashiUnimplemented("URLComponents.percentEncodedPassword") }
    }

    public var percentEncodedHost: String? {
        get { nashiUnimplemented("URLComponents.percentEncodedHost") }
        set { nashiUnimplemented("URLComponents.percentEncodedHost") }
    }

    public var percentEncodedPath: String {
        get { nashiUnimplemented("URLComponents.percentEncodedPath") }
        set { nashiUnimplemented("URLComponents.percentEncodedPath") }
    }

    public var percentEncodedQuery: String? {
        get { nashiUnimplemented("URLComponents.percentEncodedQuery") }
        set { nashiUnimplemented("URLComponents.percentEncodedQuery") }
    }

    public var percentEncodedQueryItems: [URLQueryItem]? {
        get { nashiUnimplemented("URLComponents.percentEncodedQueryItems") }
        set { nashiUnimplemented("URLComponents.percentEncodedQueryItems") }
    }

    public var percentEncodedFragment: String? {
        get { nashiUnimplemented("URLComponents.percentEncodedFragment") }
        set { nashiUnimplemented("URLComponents.percentEncodedFragment") }
    }

    public var rangeOfScheme: Range<String.Index>? { nashiUnimplemented("URLComponents.rangeOfScheme") }

    public var rangeOfUser: Range<String.Index>? { nashiUnimplemented("URLComponents.rangeOfUser") }

    public var rangeOfPassword: Range<String.Index>? { nashiUnimplemented("URLComponents.rangeOfPassword") }

    public var rangeOfHost: Range<String.Index>? { nashiUnimplemented("URLComponents.rangeOfHost") }

    public var rangeOfPort: Range<String.Index>? { nashiUnimplemented("URLComponents.rangeOfPort") }

    public var rangeOfPath: Range<String.Index>? { nashiUnimplemented("URLComponents.rangeOfPath") }

    public var rangeOfQuery: Range<String.Index>? { nashiUnimplemented("URLComponents.rangeOfQuery") }

    public var rangeOfFragment: Range<String.Index>? { nashiUnimplemented("URLComponents.rangeOfFragment") }

    public static func == (lhs: URLComponents, rhs: URLComponents) -> Bool { nashiUnimplemented("URLComponents.==(_:_:)") }

    public func hash(into hasher: inout Hasher) { nashiUnimplemented("URLComponents.hash(into:)") }

    public var description: String { nashiUnimplemented("URLComponents.description") }

    public var debugDescription: String { nashiUnimplemented("URLComponents.debugDescription") }

    public var customMirror: Mirror { nashiUnimplemented("URLComponents.customMirror") }

    public init(from decoder: any Decoder) throws { nashiUnimplemented("URLComponents.init(from:)") }

    public func encode(to encoder: any Encoder) throws { nashiUnimplemented("URLComponents.encode(to:)") }
}

public struct URLQueryItem: Hashable, Sendable, CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {
    public init(name: String, value: String?) { nashiUnimplemented("URLQueryItem.init(name:value:)") }

    public var name: String {
        get { nashiUnimplemented("URLQueryItem.name") }
        set { nashiUnimplemented("URLQueryItem.name") }
    }

    public var value: String? {
        get { nashiUnimplemented("URLQueryItem.value") }
        set { nashiUnimplemented("URLQueryItem.value") }
    }

    public static func == (lhs: URLQueryItem, rhs: URLQueryItem) -> Bool { nashiUnimplemented("URLQueryItem.==(_:_:)") }

    public func hash(into hasher: inout Hasher) { nashiUnimplemented("URLQueryItem.hash(into:)") }

    public var description: String { nashiUnimplemented("URLQueryItem.description") }

    public var debugDescription: String { nashiUnimplemented("URLQueryItem.debugDescription") }

    public var customMirror: Mirror { nashiUnimplemented("URLQueryItem.customMirror") }
}
