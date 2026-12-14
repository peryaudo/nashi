// SPDX-License-Identifier: Apache-2.0
// The classes URLResponse and HTTPURLResponse, from
// https://developer.apple.com/documentation/foundation/urlresponse,
// https://developer.apple.com/documentation/foundation/httpurlresponse and the pages of their
// members (docs/spec/Foundation/URLResponse.md). The Objective-C names are those of the pages'
// Objective-C declarations; the oracle has not printed them yet (memo U1).

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSURLResponse)
open class URLResponse: NSObject, NSSecureCoding, NSCopying, @unchecked Sendable {
    public init(url URL: URL, mimeType MIMEType: String?, expectedContentLength length: Int,
                textEncodingName name: String?) {
        nashiUnimplemented("URLResponse.init(url:mimeType:expectedContentLength:textEncodingName:)")
    }

    public convenience init(URL: URL, MIMEType: String?, expectedContentLength length: Int,
                            textEncodingName name: String?) {
        nashiUnimplemented("URLResponse.init(URL:MIMEType:expectedContentLength:textEncodingName:)")
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("URLResponse.init(coder:)")
    }

    open class var supportsSecureCoding: Bool {
        nashiUnimplemented("URLResponse.supportsSecureCoding")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("URLResponse.encode(with:)")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("URLResponse.copy(with:)")
    }

    open var url: URL? {
        nashiUnimplemented("URLResponse.url")
    }

    open var mimeType: String? {
        nashiUnimplemented("URLResponse.mimeType")
    }

    open var expectedContentLength: Int64 {
        nashiUnimplemented("URLResponse.expectedContentLength")
    }

    open var textEncodingName: String? {
        nashiUnimplemented("URLResponse.textEncodingName")
    }

    open var suggestedFilename: String? {
        nashiUnimplemented("URLResponse.suggestedFilename")
    }
}

@objc(NSHTTPURLResponse)
open class HTTPURLResponse: URLResponse, @unchecked Sendable {
    public init?(url: URL, statusCode: Int, httpVersion HTTPVersion: String?,
                 headerFields: [String: String]?) {
        nashiUnimplemented("HTTPURLResponse.init(url:statusCode:httpVersion:headerFields:)")
    }

    public convenience init?(URL url: URL, statusCode: Int, HTTPVersion: String?,
                             headerFields: [String: String]?) {
        nashiUnimplemented("HTTPURLResponse.init(URL:statusCode:HTTPVersion:headerFields:)")
    }

    public required init?(coder: NSCoder) {
        nashiUnimplemented("HTTPURLResponse.init(coder:)")
    }

    open var statusCode: Int {
        nashiUnimplemented("HTTPURLResponse.statusCode")
    }

    open var allHeaderFields: [AnyHashable: Any] {
        nashiUnimplemented("HTTPURLResponse.allHeaderFields")
    }

    open func value(forHTTPHeaderField field: String) -> String? {
        nashiUnimplemented("HTTPURLResponse.value(forHTTPHeaderField:)")
    }

    open class func localizedString(forStatusCode statusCode: Int) -> String {
        nashiUnimplemented("HTTPURLResponse.localizedString(forStatusCode:)")
    }
}
