// SPDX-License-Identifier: Apache-2.0
// Behavior and oracle observations are recorded in docs/spec/Foundation/URLResponse.md.

import ObjectiveC
import FoundationEssentials
#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif

@objc(NSURLResponse)
open class URLResponse: NSObject, NSSecureCoding, NSCopying, @unchecked Sendable {
    open private(set) var url: URL?
    open private(set) var mimeType: String?
    open private(set) var expectedContentLength: Int64
    open private(set) var textEncodingName: String?

    public init(url URL: URL, mimeType MIMEType: String?, expectedContentLength length: Int,
                textEncodingName name: String?) {
        url = URL
        mimeType = MIMEType ?? "application/octet-stream"
        expectedContentLength = Int64(length)
        textEncodingName = name
        super.init()
    }

    fileprivate init(url: URL, type: String?, length: Int64, encoding: String?) {
        self.url = url
        mimeType = type
        expectedContentLength = length
        textEncodingName = encoding
        super.init()
    }

    public required init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding,
              let reference = coder.decodeObject(of: NSURL.self, forKey: "$0")
        else { return nil }
        url = reference.bridgedValue
        mimeType = coder.decodeObject(of: NSString.self, forKey: "$1") as String?
        textEncodingName = coder.decodeObject(of: NSString.self, forKey: "$2") as String?
        expectedContentLength = coder.decodeInt64(forKey: Self.protocolPropertyKey(0))
        super.init()
    }

    open class var supportsSecureCoding: Bool { true }

    open func encode(with coder: NSCoder) {
        encodeResponse(with: coder, version: nil)
    }

    fileprivate func encodeResponse(with coder: NSCoder, version: String?) {
        coder.encode(url.map { NSURL(value: $0) })
        coder.encode(mimeType as NSString?)
        coder.encode(textEncodingName as NSString?)
        coder.encode(expectedContentLength, forKey: Self.protocolPropertyKey(0))
        coder.encode(version.map { NSMutableString(string: $0) }, forKey: Self.protocolPropertyKey(1))
        for index in 2...6 {
            coder.encode(nil, forKey: Self.protocolPropertyKey(index))
        }
    }

    fileprivate static func protocolPropertyKey(_ index: Int) -> String {
        "__nsurlrequest_proto_prop_obj_\(index)"
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    open var suggestedFilename: String? {
        let pathComponent = url?.lastPathComponent ?? ""
        let component = pathComponent == "/" ? "" : Self.cleanFilename(pathComponent)
        let fromPath = !component.isEmpty
        let base = fromPath ? component : Self.cleanFilename(url?.host(percentEncoded: false) ?? "")
        return filename(base, hasExtension: fromPath && Self.hasExtension(component))
    }

    fileprivate func filename(_ base: String, hasExtension: Bool) -> String {
        let name = base.isEmpty ? "unknown" : base
        guard !hasExtension, let type = mimeType,
              let suffix = Self.filenameExtensions[type.lowercased()] else { return name }
        return name + "." + suffix
    }

    fileprivate static func cleanFilename(_ name: String) -> String {
        let safe = name.map { character in
            character == "/" || character == ":" || character == "\0" ? "_" : character
        }
        return String(safe.drop(while: { $0 == "." }))
    }

    fileprivate static func hasExtension(_ name: String) -> Bool {
        guard let dot = name.lastIndex(of: ".") else { return false }
        return dot != name.startIndex && name.index(after: dot) != name.endIndex
    }

    // Preferred extensions observed in O3 through O3b.
    private static let filenameExtensions = [
        "application/json": "json", "application/pdf": "pdf", "application/zip": "zip",
        "application/xml": "xml", "audio/mpeg": "mp3",
        "image/gif": "gif", "image/jpeg": "jpeg", "image/png": "png", "image/webp": "webp",
        "text/css": "css", "text/csv": "csv", "text/html": "html", "text/plain": "txt",
        "video/mp4": "mp4",
    ]

    open override var description: String {
        "<\(NSStringFromClass(type(of: self))): \(ErrorText.address(of: self))> { URL: \(url?.absoluteString ?? "(null)") }"
    }
}

@objc(NSHTTPURLResponse)
open class HTTPURLResponse: URLResponse, @unchecked Sendable {
    open private(set) var statusCode: Int
    private let fields: [String: String]
    private let version: String?

    public init?(url: URL, statusCode: Int, httpVersion HTTPVersion: String?,
                 headerFields: [String: String]?) {
        self.statusCode = statusCode & 0x3ff
        version = HTTPVersion
        let fields = Self.normalizedHeaders(headerFields ?? [:])
        self.fields = fields

        let contentType = Self.field("Content-Type", in: fields)
        let parts = contentType?.split(separator: ";", omittingEmptySubsequences: false) ?? []
        let type = parts.first.map { Self.trim($0).lowercased() }.flatMap { $0.isEmpty ? nil : $0 }
        let encoding = Self.parameter("charset", in: parts.dropFirst())?.lowercased()
        let length = Self.field("Content-Length", in: fields).map(Self.parseLength) ?? -1
        super.init(url: url, type: type, length: length, encoding: encoding)
    }

    public required init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding,
              let status = coder.decodeObject(of: NSNumber.self, forKey: "$3"),
              let headers = coder.decodeObject(of: [NSDictionary.self, NSString.self], forKey: "$4") as? [String: String]
        else { return nil }
        statusCode = status.intValue & 0x3ff
        fields = Self.normalizedHeaders(headers)
        version = coder.decodeObject(of: NSString.self, forKey: Self.protocolPropertyKey(1)) as String?
        super.init(coder: coder)
    }

    open override func encode(with coder: NSCoder) {
        encodeResponse(with: coder, version: version)
        coder.encode(NSNumber(value: statusCode) as Any)
        coder.encode(fields as NSDictionary)
    }

    open var allHeaderFields: [AnyHashable: Any] { fields }

    open func value(forHTTPHeaderField field: String) -> String? {
        Self.field(field, in: fields)
    }

    open class func localizedString(forStatusCode statusCode: Int) -> String {
        httpStatusText(statusCode)
    }

    open override var suggestedFilename: String? {
        guard let disposition = value(forHTTPHeaderField: "Content-Disposition"),
              let name = Self.dispositionFilename(disposition)
        else { return super.suggestedFilename }
        let cleaned = Self.cleanFilename(name)
        guard !cleaned.isEmpty else { return super.suggestedFilename }
        return filename(cleaned, hasExtension: Self.hasExtension(cleaned))
    }

    open override var description: String {
        let headers = fields.mapValues { [$0] } as NSDictionary
        return "\(super.description) { Status Code: \(statusCode), Headers \(headers.description) }"
    }

    // O9 and O9a identify these canonical spellings. Other names keep their supplied spelling.
    private static let canonicalNames = Dictionary(uniqueKeysWithValues: [
        "Content-Type", "Content-Length", "Etag", "Www-Authenticate", "Set-Cookie",
        "Last-Modified", "Cache-Control", "Accept", "Age", "Connection",
        "Content-Disposition", "Content-Encoding", "Content-Language", "Date",
        "Expires", "Host", "Location", "Pragma", "Server", "Transfer-Encoding", "User-Agent", "Vary",
    ].map { ($0.lowercased(), $0) })

    private static func normalizedHeaders(_ headers: [String: String]) -> [String: String] {
        var retained: [String: (String, String)] = [:]
        for (name, value) in headers {
            let folded = name.lowercased()
            retained[folded] = (canonicalNames[folded] ?? retained[folded]?.0 ?? name, value)
        }
        return Dictionary(uniqueKeysWithValues: retained.values)
    }

    private static func field(_ name: String, in headers: [String: String]) -> String? {
        let folded = name.lowercased()
        return headers.first { $0.key.lowercased() == folded }?.value
    }

    private static func trim(_ value: Substring) -> String {
        String(value).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func parameter(_ name: String, in parts: ArraySlice<Substring>) -> String? {
        for part in parts {
            guard let equal = part.firstIndex(of: "="), trim(part[..<equal]).lowercased() == name
            else { continue }
            let value = trim(part[part.index(after: equal)...])
            if !value.isEmpty { return value }
        }
        return nil
    }

    private static func parseLength(_ value: String) -> Int64 {
        let length = value.withCString { strtoll($0, nil, 10) }
        return length < 0 ? -1 : length
    }

    private static func dispositionFilename(_ disposition: String) -> String? {
        var parts: [String] = []
        var part = ""
        var quoted = false
        var escaped = false
        for character in disposition {
            if escaped {
                part.append(character)
                escaped = false
            } else if character == "\\" && quoted {
                escaped = true
            } else if character == "\"" {
                quoted.toggle()
            } else if character == ";" && !quoted {
                parts.append(part)
                part = ""
            } else {
                part.append(character)
            }
        }
        parts.append(part)
        let parameters = parts.map { $0[...] }.dropFirst()
        if let extended = parameter("filename*", in: parameters) {
            let pieces = extended.split(separator: "'", maxSplits: 2, omittingEmptySubsequences: false)
            if pieces.count == 3, pieces[0].lowercased() == "utf-8",
               let decoded = URLComponents(string: "#\(pieces[2])")?.fragment, !decoded.isEmpty {
                return decoded
            }
        }
        return parameter("filename", in: parameters)
    }
}
