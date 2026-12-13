// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsurl and its member pages.
// Section references are to docs/spec/Foundation/NSURL.md.

import ObjectiveC
import FoundationEssentials

public let NSURLFileScheme = "file"

@objc(NSURL)
open class NSURL: NSObject, NSCopying, NSSecureCoding, @unchecked Sendable {
    private struct Storage {
        let value: URL
        let port: NSNumber?
        let invalidPath: Bool
        let originalBytes: Data?

        init(_ value: URL, invalidPath: Bool = false, originalBytes: Data? = nil) {
            self.value = value
            port = value.referencePort.map { NSNumber(value: $0) }
            self.invalidPath = invalidPath
            self.originalBytes = originalBytes
        }
    }

    private let storage: Storage
    private var value: URL { storage.value }

    internal init(value: URL, invalidPath: Bool = false, originalBytes: Data? = nil) {
        storage = Storage(value, invalidPath: invalidPath, originalBytes: originalBytes)
        super.init()
    }

    internal var bridgedValue: URL { value.holdingReference(self) }

    // C1-C8. The reference type admits an empty string, including with a base.
    public override convenience init() {
        self.init(string: "")!
    }

    public convenience init?(string URLString: String) {
        self.init(string: URLString, relativeTo: nil)
    }

    public convenience init?(string URLString: String, encodingInvalidCharacters: Bool) {
        guard let url = URL(referenceString: URLString, base: nil, encode: encodingInvalidCharacters) else { return nil }
        self.init(value: url)
    }

    public init?(string URLString: String, relativeTo baseURL: URL?) {
        guard let url = URL(referenceString: URLString, base: baseURL) else { return nil }
        storage = Storage(url)
        super.init()
    }

    @available(iOS, deprecated: 9.0)
    public convenience init?(scheme: String, host: String?, path: String) {
        precondition(path.hasPrefix("/"))
        let authority = URL.encodeReferencePart(host ?? "", pathComponent: false)
        let suffix = URL.encodeReferencePart(path, pathComponent: false)
        self.init(string: scheme + "://" + authority + suffix)
    }

    // F1-F11. The file initializers can represent an invalid system path (F8).
    private convenience init(path: String, directory: Bool?, base: URL?) {
        let url = URL(referencePath: path, directory: directory, base: base)
        self.init(value: url ?? URL(fileURLWithPath: path, isDirectory: directory ?? path.hasSuffix("/"),
                                    relativeTo: base), invalidPath: url == nil)
    }

    public convenience init(fileURLWithPath path: String, isDirectory isDir: Bool, relativeTo baseURL: URL?) {
        self.init(path: path, directory: isDir, base: baseURL)
    }

    public convenience init(fileURLWithPath path: String, relativeTo baseURL: URL?) {
        self.init(path: path, directory: nil, base: baseURL)
    }

    public convenience init(fileURLWithPath path: String, isDirectory isDir: Bool) {
        self.init(path: path, directory: isDir, base: nil)
    }

    public convenience init(fileURLWithPath path: String) {
        self.init(path: path, directory: nil, base: nil)
    }

    open class func fileURL(withPath path: String, isDirectory isDir: Bool, relativeTo baseURL: URL?) -> URL {
        NSURL(fileURLWithPath: path, isDirectory: isDir, relativeTo: baseURL).bridgedValue
    }

    open class func fileURL(withPath path: String, relativeTo baseURL: URL?) -> URL {
        NSURL(fileURLWithPath: path, relativeTo: baseURL).bridgedValue
    }

    open class func fileURL(withPath path: String, isDirectory isDir: Bool) -> URL {
        fileURL(withPath: path, isDirectory: isDir, relativeTo: nil)
    }

    open class func fileURL(withPath path: String) -> URL {
        precondition(!path.isEmpty)
        return fileURL(withPath: path, relativeTo: nil)
    }

    open class func fileURL(withPathComponents components: [String]) -> URL? {
        guard let first = components.first else { return nil }
        let parts = components.flatMap { $0.split(separator: "/") }
        let path = (first.hasPrefix("/") ? "/" : "") + parts.joined(separator: "/")
        return URL(referencePath: path, directory: components.last == "/", base: nil)
    }

    public convenience init(fileURLWithFileSystemRepresentation path: UnsafePointer<CChar>,
                            isDirectory isDir: Bool, relativeTo baseURL: URL?) {
        self.init(value: URL(referencePath: path, directory: isDir, base: baseURL))
    }

    open class func fileURL(withFileSystemRepresentation path: UnsafePointer<CChar>,
                            isDirectory isDir: Bool, relativeTo baseURL: URL?) -> URL {
        URL(referencePath: path, directory: isDir, base: baseURL)
    }

    // E1-E3. Preserve bytes independently of any encoding done to parse the text.
    public convenience init(dataRepresentation data: Data, relativeTo baseURL: URL?) {
        self.init(value: URL(referenceData: data, base: baseURL), originalBytes: data)
    }

    public convenience init(absoluteURLWithDataRepresentation data: Data, relativeTo baseURL: URL?) {
        self.init(value: NSURL.absoluteURL(withDataRepresentation: data, relativeTo: baseURL))
    }

    open class func absoluteURL(withDataRepresentation data: Data, relativeTo baseURL: URL?) -> URL {
        NSURL(dataRepresentation: data, relativeTo: baseURL).absoluteURL!
    }

    open var dataRepresentation: Data { storage.originalBytes ?? Data(relativeString.utf8) }

    // P1-P12. Resolve using the reference type's rules before decoding path characters.
    open var relativeString: String { value.relativeString }
    open var baseURL: URL? { value.baseURL }
    open var absoluteString: String? { storage.invalidPath ? nil : value.referenceAbsoluteString }
    open var absoluteURL: URL? {
        guard let absoluteString else { return nil }
        if baseURL == nil { return bridgedValue }
        if storage.originalBytes != nil {
            return URL(referenceData: Data(absoluteString.utf8), base: nil)
        }
        return URL(referenceString: absoluteString, base: nil)
    }

    open var scheme: String? { value.scheme }
    open var user: String? { value.user }
    open var password: String? { value.password }
    open var host: String? { value.host }
    open var port: NSNumber? { storage.port }
    open var query: String? { value.query }
    open var fragment: String? { value.fragment }
    open var resourceSpecifier: String? { value.referenceSpecifier }
    open var isFileURL: Bool { value.isFileURL }
    open var hasDirectoryPath: Bool { value.hasDirectoryPath }
    @available(iOS, deprecated: 13.0)
    open var parameterString: String? { nil } // D17

    open var relativePath: String? { value.decodedReferencePath }
    open var path: String? { baseURL == nil ? relativePath : absoluteURL?.decodedReferencePath }
    open var pathComponents: [String]? {
        guard let path else { return nil }
        let root = path.hasPrefix("/") ? ["/"] : []
        return root + path.split(separator: "/").map(String.init)
    }
    open var lastPathComponent: String? { pathComponents.map { $0.last ?? "" } }
    open var pathExtension: String? { path == nil ? nil : value.pathExtension }

    // G1-G4. Keep escaped slashes in the file system representation, stopping at
    // an embedded NUL or the last available byte even on failure.
    open var fileSystemRepresentation: UnsafePointer<CChar> {
        guard !storage.invalidPath, let text = value.referenceFileSystemString else {
            preconditionFailure("The URL has no file system representation")
        }
        return (text as NSString).utf8String!
    }

    open func getFileSystemRepresentation(_ buffer: UnsafeMutablePointer<CChar>, maxLength maxBufferLength: Int) -> Bool {
        !storage.invalidPath && value.writeReferencePath(buffer, capacity: maxBufferLength)
    }

    // A1-A9. Edit the escaped relative path in place between the authority and query.
    open func appendingPathComponent(_ pathComponent: String, isDirectory: Bool) -> URL? {
        guard let path = value.referencePath else { return nil }
        let separator = path.hasSuffix("/") || pathComponent.hasPrefix("/") ? "" : "/"
        let component = URL.encodeReferencePart(pathComponent, pathComponent: true)
        return value.replacingReferencePath(path + separator + component + (isDirectory ? "/" : ""))
    }

    open func appendingPathComponent(_ pathComponent: String) -> URL? {
        guard isFileURL else { return appendingPathComponent(pathComponent, isDirectory: false) }
        // A3. Check the resource without treating a trailing slash as a directory hint.
        var child = pathComponent[...]
        while child.last == "/" { child.removeLast() }
        return value.appendingPathComponent(String(child))
    }

    open func appendingPathExtension(_ pathExtension: String) -> URL? {
        guard var path = value.referencePath, URL.validReferenceExtension(pathExtension) else { return nil }
        if pathExtension.isEmpty { return bridgedValue }
        let keepSlash = path.count > 1 && path.hasSuffix("/")
        if keepSlash { path.removeLast() }
        let ext = URL.encodeReferencePart(pathExtension, pathComponent: true)
        return value.replacingReferencePath(path + "." + ext + (keepSlash ? "/" : ""))
    }

    open var deletingLastPathComponent: URL? {
        guard var path = value.referencePath else { return nil }
        if path.hasSuffix("/") { path.removeLast() }
        let last = path.split(separator: "/", omittingEmptySubsequences: false).last
        if path.isEmpty || last == ".." {
            return value.replacingReferencePath(String(path) + (value.referencePath!.isEmpty ? "" : "/") + "../")
        }
        return value.deletingLastPathComponent()
    }

    open var deletingPathExtension: URL? { value.deletingPathExtension() }
    open var standardized: URL? { value.standardizedReference }
    open var standardizingPath: URL? { value.standardizedFileURL }
    open var resolvingSymlinksInPath: URL? {
        guard isFileURL else { return bridgedValue }
        return URL(fileURLWithPath: value.resolvingSymlinksInPath().path)
    }

    // Q1-Q7, T1-T5. The description selectors are supplied by NSURLDescription.m.
    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSURL else { return false }
        return value == other.value
    }

    open override var hash: Int { value.hashValue }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any { self }

    @available(*, deprecated)
    open var customPlaygroundQuickLook: PlaygroundQuickLook { .url(absoluteString ?? relativeString) }

    // docs/spec/Foundation/NSCoding.md K5, R9.
    @objc open class var supportsSecureCoding: Bool { true }

    // B12. Subclasses outside Foundation cannot inherit the internal value initializer.
    public required init?(coder: NSCoder) {
        let base = coder.decodeObject(of: NSURL.self, forKey: "NS.base")
        guard let text = coder.decodeObject(of: NSString.self, forKey: "NS.relative"),
              coder.error == nil,
              let url = URL(referenceString: text as String, base: base?.bridgedValue) else { return nil }
        storage = Storage(url)
        super.init()
    }

    open func encode(with coder: NSCoder) {
        coder.encode(baseURL, forKey: "NS.base")
        coder.encode(relativeString, forKey: "NS.relative")
    }

    fileprivate var descriptionText: String { value.description }
}

@_cdecl("_NashiURLDescription")
internal func urlDescription(_ url: NSURL) -> NSString {
    url.descriptionText as NSString
}
