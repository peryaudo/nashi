// SPDX-License-Identifier: Apache-2.0

internal struct ItemProviderTransfer<Value>: @unchecked Sendable {
    let value: Value
}

internal enum ItemProviderTypes {
    // Foundation/NSItemProvider.md U-Q1, U-Q3 and U-T5.
    private static let parents: [String: [String]] = [
        "public.utf8-plain-text": ["public.plain-text"],
        "public.utf16-plain-text": ["public.plain-text"],
        "public.utf16-external-plain-text": ["public.plain-text"],
        "public.plain-text": ["public.text"],
        "public.text": ["public.data", "public.content"],
        "public.data": ["public.item"],
        "public.file-url": ["public.url"],
        "public.json": ["public.text"],
        "public.png": ["public.image"],
        "public.image": ["public.data", "public.content"],
    ]

    static func conforms(_ identifier: String, to target: String) -> Bool {
        conformsCanonical(identifier.lowercased(), to: target.lowercased())
    }

    private static func conformsCanonical(_ identifier: String, to target: String) -> Bool {
        if identifier == target { return true }
        return parents[identifier]?.contains { conformsCanonical($0, to: target) } ?? false
    }

    private static let filenameTypes = [
        "txt": "public.plain-text",
        "json": "public.json",
        "png": "public.png",
    ]

    static func identifier(for filenameExtension: String) -> String {
        let tag = filenameExtension.lowercased()
        if let identifier = filenameTypes[tag] { return identifier }
        guard !tag.isEmpty else { return "public.data" }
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

    static func filenameExtension(for identifier: String) -> String? {
        let identifier = identifier.lowercased()
        if conforms(identifier, to: "public.plain-text") { return "txt" }
        return filenameTypes.first { $0.value == identifier }?.key
    }
}
