// SPDX-License-Identifier: Apache-2.0
// Where the Base64 members of NSData answer otherwise than those of Data
// (docs/spec/Foundation/ValueClasses.md, E3 and E6): both line lengths together ask for no lines,
// and `ignoreUnknownCharacters` skips what is not of the alphabet and decodes the characters
// left four at a time.

import FoundationEssentials

extension NSData {
    /// The options Data encodes by: without a line length when both are given (E3).
    internal static func lineOptions(_ options: NSData.Base64EncodingOptions) -> NSData.Base64EncodingOptions {
        let lengths: NSData.Base64EncodingOptions = [.lineLength64Characters, .lineLength76Characters]
        return options.isSuperset(of: lengths) ? options.subtracting(lengths) : options
    }

    internal static func decodedBase64(_ text: String, _ options: NSData.Base64DecodingOptions) -> Data? {
        options.contains(.ignoreUnknownCharacters) ? decodeIgnoringUnknown(text.utf8) : Data(base64Encoded: text, options: options)
    }

    internal static func decodedBase64(_ text: Data, _ options: NSData.Base64DecodingOptions) -> Data? {
        options.contains(.ignoreUnknownCharacters) ? decodeIgnoringUnknown(text) : Data(base64Encoded: text, options: options)
    }

    /// E6: the characters of the alphabet and `=` must make whole groups of four, of which there may
    /// be none. A `=` stands for six zero bits; one or two at the very end take the bytes they pad
    /// away. More than two there pad no byte, and the text cannot be decoded.
    private static func decodeIgnoringUnknown(_ text: some Sequence<UInt8>) -> Data? {
        var bytes: [UInt8] = []
        var group: UInt32 = 0
        var characters = 0
        var padding = 0
        for character in text {
            let bits: UInt8
            switch character {
            case UInt8(ascii: "A")...UInt8(ascii: "Z"): bits = character - UInt8(ascii: "A")
            case UInt8(ascii: "a")...UInt8(ascii: "z"): bits = character - UInt8(ascii: "a") + 26
            case UInt8(ascii: "0")...UInt8(ascii: "9"): bits = character - UInt8(ascii: "0") + 52
            case UInt8(ascii: "+"): bits = 62
            case UInt8(ascii: "/"): bits = 63
            case UInt8(ascii: "="): bits = 0
            default: continue
            }
            padding = character == UInt8(ascii: "=") ? padding + 1 : 0
            group = group << 6 | UInt32(bits)
            characters += 1
            if characters % 4 == 0 {
                bytes += [UInt8(truncatingIfNeeded: group >> 16), UInt8(truncatingIfNeeded: group >> 8), UInt8(truncatingIfNeeded: group)]
            }
        }
        guard characters % 4 == 0, padding <= 2 else {
            return nil
        }
        return Data(bytes.dropLast(padding))
    }
}
