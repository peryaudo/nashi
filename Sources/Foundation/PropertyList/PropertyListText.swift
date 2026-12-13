// SPDX-License-Identifier: Apache-2.0
// PropertyList.md R10. The declaration selects the encoding of the entire document.
// ISO-8859-2 and its aliases are listed in swift-foundation's IANACharsetNames.swift.

import FoundationEssentials
internal import _FoundationICU

internal func decodePropertyListText(_ bytes: UnsafeRawBufferPointer, _ encoding: UInt) -> [UInt16]? {
    guard encoding == String.Encoding.isoLatin2.rawValue else {
        return decodeText(bytes, StringEncoding(encoding, for: "PropertyListSerialization.propertyList(from:options:format:)"))
    }

    // ISO 8859-2 maps every byte to one UTF-16 unit. Bound each ICU call to its Int32 length.
    var status = U_ZERO_ERROR
    guard let converter = swift_ucnv_open("ISO-8859-2", &status) else { return nil }
    defer { swift_ucnv_close(converter) }
    let input = bytes.bindMemory(to: CChar.self)
    var units = [UInt16](repeating: 0, count: input.count)
    return units.withUnsafeMutableBufferPointer { output in
        var start = 0
        while start < input.count {
            let count = Int32(clamping: input.count - start)
            let written = swift_ucnv_toUChars(converter, output.baseAddress! + start, count, input.baseAddress! + start, count, &status)
            guard status.rawValue <= 0, written == count else { return false }
            start += Int(count)
        }
        return true
    } ? units : nil
}
