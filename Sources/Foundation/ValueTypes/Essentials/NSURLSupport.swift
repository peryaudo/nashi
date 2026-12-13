// SPDX-License-Identifier: Apache-2.0
// Access to swift-foundation's URL parser and storage for Foundation/URL/NSURL.swift.
// docs/spec/Foundation/NSURL.md [SF], C1, F8-F11, P1-P11, A1-A7 and B2-B4.

@preconcurrency import Glibc
internal import Synchronization

extension URL {
    // Keep the object on the shared value storage. Its own view of the same parsed
    // data has a fresh cache, so the two sides never retain one another.
    package func referenceObject<T: AnyObject & Sendable>(_ make: (URL) -> T) -> T {
        _url.reference.withLock { cached in
            if let cached { return cached as! T }
            let object = make(URL(_URL(url: _url)))
            cached = object
            return object
        }
    }

    package func holdingReference(_ object: any AnyObject & Sendable) -> URL {
        let copy = _URL(url: _url)
        copy.reference.withLock { $0 = object }
        return URL(copy)
    }

    package init?(referenceString: String, base: URL?, encode: Bool = true) {
        guard let info = _URLInfo.parse(string: referenceString, encodingInvalidCharacters: encode) else { return nil }
        self.init(_URL(info: info, relativeTo: base))
    }

    package init(referenceData: Data, base: URL?) {
        if let parsed = URL(dataRepresentation: referenceData, relativeTo: base) {
            self = parsed
            return
        }
        // E3, N12. Split the original text without validation so a scheme still
        // overrides the base even when the authority is malformed.
        let utf8 = String(data: referenceData, encoding: .utf8)
        var text = utf8 ?? String(data: referenceData, encoding: .isoLatin1)!
        var info = _URLInfo(string: text)
        var flags: _URLFlags = utf8 == nil ? [.hasNonUTF8Encoding] : []
        text.withUTF8 { URL.parse(UTF8.self, buffer: $0, into: &info, flags: &flags) }
        info.flags = flags
        self.init(_URL(info: info, relativeTo: base))
    }

    package init(referencePath: UnsafePointer<CChar>, directory: Bool, base: URL?) {
        let parsed = _URLInfo.parse(fileSystemRepresentation: referencePath, length: strlen(referencePath),
                                    compatibility: .cfURL, isDirectory: directory, relativeTo: base)
        self.init(_URL(info: parsed.info, relativeTo: parsed.baseURL))
    }

    package init?(referencePath: String, directory: Bool?, base: URL?) {
        guard !referencePath.isEmpty else {
            self.init(referenceString: "", base: nil)
            return
        }
        guard let result = referencePath._withDecomposedFileSystemRepresentation({ path -> URL? in
            guard let path else { return nil }
            let isDirectory = directory ?? referencePath.hasSuffix("/")
            let url = URL(referencePath: path, directory: isDirectory, base: base)
            if directory == nil && !isDirectory && url._url.checkResourceIsDirectory() == true {
                return URL(referencePath: path, directory: true, base: base)
            }
            return url
        }) else { return nil }
        self = result
    }

    package var referencePort: Int32? {
        if !_url.hasAuthority { return baseURL?.referencePort }
        guard let digits = _url._info.portString, !digits.isEmpty,
              digits.utf8.allSatisfy(isASCIIDigit) else { return nil }
        return Int32(digits) ?? .max
    }

    package var referenceAbsoluteString: String {
        guard let baseURL else { return relativeString }
        if relativeString.isEmpty { return baseURL.absoluteString }
        let resolved = _url.resolvedString(useRFC1808: true)
        guard !baseURL._url.hasAuthority, !_url.hasAuthority else { return resolved }
        let prefix = scheme.map { $0 + ":" } ?? ""
        return prefix + "//" + resolved.dropFirst(prefix.count)
    }

    package var referenceSpecifier: String {
        let info = _url._info
        if info.hasHost && !info.flags.contains(.hasOldNetLocation) {
            return String(relativeString[info.path.startIndex...])
        }
        guard let scheme = info.scheme else { return relativeString }
        return String(relativeString.dropFirst(scheme.count + 1))
    }

    package var referencePath: Substring? {
        _url._info.flags.contains(.hasOldPath) ? _url._info.path : nil
    }

    package var decodedReferencePath: String? {
        guard let path = referencePath, var text = URLEncoder.percentDecode(string: String(path)) else { return nil }
        if text.hasSuffix("/") && text != "/" { text.removeLast() }
        return text
    }

    // G2-G3. Decode NUL before conversion so the file system encoder reports
    // an embedded NUL without rejecting a literal "%00" in a file name.
    private var referenceFilePath: String? {
        let encoded = path(percentEncoded: true)
        guard encoded.contains("%00") else { return _url.fileSystemPath }
        let slash = PercentDecodingASCIIExclusionMask(rawValue: 1 << UInt8(ascii: "/"))
        return URLEncoder.percentDecode(string: encoded, excludingASCII: slash)
    }

    package var referenceFileSystemString: String? {
        referenceFilePath?._withDecomposedFileSystemRepresentation { $0.map { String(cString: $0) } }
    }

    package func writeReferencePath(_ buffer: UnsafeMutablePointer<CChar>, capacity: Int) -> Bool {
        guard capacity > 0, let path = referenceFilePath else { return false }
        let size = min(capacity, path.maxFileSystemRepresentationSize)
        return buffer.withMemoryRebound(to: UInt8.self, capacity: size) {
            path._decomposed(.hfsPlus, into: .init(start: $0, count: size), nullTerminated: true) != nil
        }
    }

    package func replacingReferencePath(_ path: String) -> URL? {
        var text = relativeString
        let original = _url._info.path
        text.replaceSubrange(original.startIndex..<original.endIndex, with: path)
        return URL(referenceString: text, base: baseURL)
    }

    package static func encodeReferencePart(_ part: String, pathComponent: Bool) -> String {
        URLEncoder.percentEncode(string: part, component: pathComponent ? .pathNoSemicolon : .query,
                                 skipAlreadyEncoded: false)
    }

    package static func validReferenceExtension(_ ext: String) -> Bool {
        var text = ext
        return text.withUTF8 { $0.span.isValidPathExtension }
    }

    package var standardizedReference: URL? {
        guard let path = referencePath, !path.isEmpty else { return self }
        var bytes = Array(path.utf8)
        let length = bytes.withUnsafeMutableBufferPointer { resolveDotSegmentsInPlace(buffer: $0) }
        var reduced = String(decoding: bytes.prefix(length), as: UTF8.self)
        if reduced != "/" && !path.hasSuffix("/") && reduced.hasSuffix("/") { reduced.removeLast() }
        return replacingReferencePath(reduced)
    }
}
