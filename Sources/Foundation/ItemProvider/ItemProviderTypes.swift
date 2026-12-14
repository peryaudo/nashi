// SPDX-License-Identifier: Apache-2.0

internal import NashiRuntime

internal struct ItemProviderTransfer<Value>: @unchecked Sendable {
    let value: Value
}

internal enum ItemProviderTypes {
    // Foundation/NSItemProvider.md, “Type declarations and registry coverage”.
    private static let parents: [String: [String]] = [
        "public.utf8-plain-text": ["public.plain-text"],
        "public.utf16-plain-text": ["public.plain-text"],
        "public.utf16-external-plain-text": ["public.plain-text"],
        "public.plain-text": ["public.text"],
        "public.text": ["public.data", "public.content"],
        "public.data": ["public.item"],
        "public.item": [],
        "public.content": [],
        "public.composite-content": ["public.content"],
        "public.url": ["public.data"],
        "public.html": ["public.text"],
        "public.rtf": ["public.text"],
        "com.adobe.pdf": ["public.data", "public.composite-content"],
        "public.jpeg": ["public.image"],
        "public.file-url": ["public.url"],
        "public.json": ["public.text"],
        "public.png": ["public.image"],
        "public.image": ["public.data", "public.content"],
    ]

    static func conformance(_ identifier: String, to target: String) -> Bool? {
        let identifier = identifier.lowercased()
        let target = target.lowercased()
        if identifier == target { return true }
        guard parents[identifier] != nil else {
            return identifier.hasPrefix("public.") ? nil : false
        }
        return inherits(identifier, from: target)
    }

    private static func inherits(_ identifier: String, from target: String) -> Bool {
        identifier == target || parents[identifier]?.contains { inherits($0, from: target) } == true
    }

    private static let filenameTypes = [
        "txt": "public.plain-text",
        "json": "public.json",
        "png": "public.png",
        "htm": "public.html",
        "html": "public.html",
        "jpeg": "public.jpeg",
        "jpg": "public.jpeg",
        "pdf": "com.adobe.pdf",
        "rtf": "public.rtf",
    ]

    static func identifier(for filenameExtension: String) -> String {
        let tag = filenameExtension.lowercased().decomposedStringWithCanonicalMapping
        if let identifier = filenameTypes[tag] { return identifier }
        return dynamicFilenameIdentifier(tag)
    }

    private static func dynamicFilenameIdentifier(_ tag: String) -> String {
        // The recorded filename tags decode as "1=" followed by the extension.
        let alphabet = Array("abcdefghkmnpqrstuvwxyz0123456789".utf8)
        var encoded = Array("dyn.a".utf8)
        var bits = 0
        var pending = 0
        for byte in ("1=" + tag).utf8 {
            pending = (pending << 8) | Int(byte)
            bits += 8
            while bits >= 5 {
                bits -= 5
                encoded.append(alphabet[pending >> bits])
                pending &= (1 << bits) - 1
            }
        }
        if bits > 0 { encoded.append(alphabet[pending << (5 - bits)]) }
        return String(decoding: encoded, as: UTF8.self)
    }

    static func filenameExtension(for identifier: String) -> String {
        if identifier.lowercased() == "public.utf8-plain-text" { return "txt" }
        nashiUnimplemented("ItemProviderTypes.filenameExtension(for:)")
    }
}
