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

    // docs/spec/Foundation/URLResponse.md O6 (secure keyed archive round trips).
    open class var supportsSecureCoding: Bool { true }

    open func encode(with coder: NSCoder) {
        encodeResponse(with: coder, version: nil, isHTTP: false)
    }

    fileprivate func encodeResponse(with coder: NSCoder, version: String?, isHTTP: Bool) {
        coder.encode(url.map { NSURL(value: $0) })
        let archivedMIMEType = isHTTP
            ? mimeType.map { NSMutableString(string: $0) as NSString }
            : mimeType as NSString?
        coder.encode(archivedMIMEType)
        coder.encode(textEncodingName as NSString?)
        coder.encode(expectedContentLength, forKey: Self.protocolPropertyKey(0))
        coder.encode(version as NSString?, forKey: Self.protocolPropertyKey(1))
        // O36: HTTP has both extra protocol keys only when it has a MIME type.
        let lastProtocolProperty = isHTTP && mimeType == nil ? 4 : 6
        for index in 2...lastProtocolProperty {
            coder.encode(nil, forKey: Self.protocolPropertyKey(index))
        }
    }

    fileprivate static func protocolPropertyKey(_ index: Int) -> String {
        "__nsurlrequest_proto_prop_obj_\(index)"
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    internal func sessionCopy() -> URLResponse {
        guard let url else { return self }
        if let http = self as? HTTPURLResponse {
            return http.sessionHTTPCopy(url: url)
        }
        return URLResponse(url: url, type: mimeType, length: expectedContentLength, encoding: textEncodingName)
    }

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

    // Preferred extensions from the 2026-12-10 MIME registry sweep and observed aliases (O3c, O33).
    private static let filenameExtensions = [
        "application/dicom": "dcm",
        "application/epub+zip": "epub",
        "application/geo+json": "geojson",
        "application/gzip": "gz",
        "application/java-archive": "jar",
        "application/json": "json",
        "application/mac-binhex40": "hqx",
        "application/msword": "doc",
        "application/mxf": "mxf",
        "application/pdf": "pdf",
        "application/postscript": "ps",
        "application/vnd.apple.mpegurl": "m3u",
        "application/vnd.ms-excel": "xls",
        "application/vnd.ms-excel.sheet.binary.macroenabled.12": "xlsb",
        "application/vnd.ms-excel.sheet.macroenabled.12": "xlsm",
        "application/vnd.ms-excel.template.macroenabled.12": "xltm",
        "application/vnd.ms-powerpoint": "ppt",
        "application/vnd.ms-powerpoint.presentation.macroenabled.12": "pptm",
        "application/vnd.ms-powerpoint.slideshow.macroenabled.12": "ppsm",
        "application/vnd.ms-powerpoint.template.macroenabled.12": "potm",
        "application/vnd.ms-word.document.macroenabled.12": "docm",
        "application/vnd.ms-word.template.macroenabled.12": "dotm",
        "application/vnd.oasis.opendocument.chart": "odc",
        "application/vnd.oasis.opendocument.chart-template": "otc",
        "application/vnd.oasis.opendocument.database": "odb",
        "application/vnd.oasis.opendocument.formula": "odf",
        "application/vnd.oasis.opendocument.formula-template": "otf",
        "application/vnd.oasis.opendocument.graphics": "odg",
        "application/vnd.oasis.opendocument.graphics-template": "otg",
        "application/vnd.oasis.opendocument.image": "odi",
        "application/vnd.oasis.opendocument.image-template": "oti",
        "application/vnd.oasis.opendocument.presentation": "odp",
        "application/vnd.oasis.opendocument.presentation-template": "otp",
        "application/vnd.oasis.opendocument.spreadsheet": "ods",
        "application/vnd.oasis.opendocument.spreadsheet-template": "ots",
        "application/vnd.oasis.opendocument.text": "odt",
        "application/vnd.oasis.opendocument.text-master": "odm",
        "application/vnd.oasis.opendocument.text-template": "ott",
        "application/vnd.oasis.opendocument.text-web": "oth",
        "application/vnd.openxmlformats-officedocument.presentationml.presentation": "pptx",
        "application/vnd.openxmlformats-officedocument.presentationml.slideshow": "ppsx",
        "application/vnd.openxmlformats-officedocument.presentationml.template": "potx",
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet": "xlsx",
        "application/vnd.openxmlformats-officedocument.spreadsheetml.template": "xltx",
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document": "docx",
        "application/vnd.openxmlformats-officedocument.wordprocessingml.template": "dotx",
        "application/x-7z-compressed": "7z",
        "application/x-tar": "tar",
        "application/x-x509-ca-cert": "cer",
        "application/xhtml+xml": "xhtml",
        "application/xml": "xml",
        "application/zip": "zip",
        "audio/3gpp": "3gp",
        "audio/3gpp2": "3g2",
        "audio/aac": "aac",
        "audio/ac3": "ac3",
        "audio/amr": "amr",
        "audio/basic": "au",
        "audio/dls": "dls",
        "audio/eac3": "eac3",
        "audio/flac": "flac",
        "audio/mp4": "mp4",
        "audio/mp4a-latm": "mp4",
        "audio/mpeg": "mp3",
        "audio/ogg": "ogg",
        "audio/wav": "wav",
        "audio/wave": "wav",
        "audio/x-wav": "wav",
        "font/otf": "otf",
        "font/ttf": "ttf",
        "image/avci": "avci",
        "image/avcs": "avcs",
        "image/avif": "avif",
        "image/bmp": "bmp",
        "image/gif": "gif",
        "image/heic": "heic",
        "image/heic-sequence": "heics",
        "image/heif": "heif",
        "image/heif-sequence": "heifs",
        "image/jp2": "jp2",
        "image/jpeg": "jpeg",
        "image/jxl": "jxl",
        "image/png": "png",
        "image/svg+xml": "svg",
        "image/tiff": "tiff",
        "image/vnd.adobe.photoshop": "psd",
        "image/vnd.microsoft.icon": "ico",
        "image/webp": "webp",
        "model/gltf+json": "gltf",
        "model/gltf-binary": "glb",
        "model/obj": "obj",
        "model/vnd.usdz+zip": "usdz",
        "text/calendar": "ics",
        "text/css": "css",
        "text/csv": "csv",
        "text/directory": "vcf",
        "text/html": "html",
        "text/javascript": "js",
        "text/plain": "txt",
        "text/rtf": "rtf",
        "text/tab-separated-values": "tsv",
        "text/vcard": "vcf",
        "text/vtt": "vtt",
        "text/xml": "xml",
        "video/3gpp": "3gp",
        "video/3gpp2": "3g2",
        "video/mp4": "mp4",
        "video/mp4v-es": "mp4",
        "video/mpeg": "mpg",
        "video/quicktime": "mov",
        "video/webm": "webm",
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

    fileprivate func sessionHTTPCopy(url: URL) -> HTTPURLResponse {
        HTTPURLResponse(url: url, statusCode: statusCode, httpVersion: version, headerFields: fields)!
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
        encodeResponse(with: coder, version: version, isHTTP: true)
        coder.encode(NSNumber(value: statusCode) as Any)
        coder.encode(NSMutableDictionary(dictionary: fields))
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

    // Canonical spellings from the 2026-11-02 field-name registry sweep (O34).
    private static let canonicalNames = Dictionary(uniqueKeysWithValues: [
        "Accept",
        "Accept-Encoding",
        "Accept-Language",
        "Accept-Ranges",
        "Access-Control-Allow-Origin",
        "Age",
        "Alt-Svc",
        "Authentication-Info",
        "Authorization",
        "Cache-Control",
        "Connection",
        "Content-Disposition",
        "Content-Encoding",
        "Content-Language",
        "Content-Length",
        "Content-Location",
        "Content-Type",
        "Cookie",
        "Date",
        "Etag",
        "Expect",
        "Expires",
        "Host",
        "If-Modified-Since",
        "If-None-Match",
        "If-Range",
        "Keep-Alive",
        "Last-Modified",
        "Link",
        "Location",
        "Origin",
        "Pragma",
        "Priority",
        "Proxy-Authenticate",
        "Proxy-Authentication-Info",
        "Proxy-Authorization",
        "Range",
        "Referer",
        "Sec-WebSocket-Accept",
        "Sec-WebSocket-Extensions",
        "Sec-WebSocket-Key",
        "Sec-WebSocket-Protocol",
        "Sec-WebSocket-Version",
        "Server",
        "Set-Cookie",
        "Set-Cookie2",
        "Strict-Transport-Security",
        "Transfer-Encoding",
        "Upgrade",
        "User-Agent",
        "Vary",
        "Via",
        "Www-Authenticate",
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
                return decoded.decomposedStringWithCanonicalMapping
            }
        }
        return parameter("filename", in: parameters)
    }
}
