// SPDX-License-Identifier: Apache-2.0
// PropertyList.md R8, R10, S16, N16, N22. Decode a declared legacy encoding across the whole
// document, rejecting invalid sequences instead of inserting replacement characters.

internal import _FoundationICU

internal func decodePropertyListText(_ bytes: UnsafeRawBufferPointer, codePage page: Int) -> [UInt16]? {
    switch page {
    case 874, 1250...1258:
        return decodeWindowsPropertyListText(bytes, codePage: page)
    default:
        guard var units = decodePropertyListText(bytes, "ibm-\(page)"),
              units.count == bytes.count else { return nil }
        // Preserve ASCII control bytes that the IBM converters remap.
        for (index, byte) in bytes.enumerated() {
            switch byte {
            case 0x1A, 0x1C, 0x7F: units[index] = UInt16(byte)
            default: break
            }
        }
        return units
    }
}

private func decodeWindowsPropertyListText(_ bytes: UnsafeRawBufferPointer, codePage page: Int) -> [UInt16]? {
    // Use the Windows Thai mapping explicitly because TIS-620 is also an IBM alias.
    let name = page == 874 ? "windows-874-2000" : "windows-\(page)"
    guard let units = decodePropertyListText(bytes, name) else { return nil }
    // Preserve the C1 mappings on Baltic Windows (N22).
    if page == 1257 { return units }
    // The STOP callback accepts C1 and private-use mappings supplied by ICU.
    // Windows Greek also maps AA to U+00AA, which the oracle rejects.
    guard !units.contains(where: {
        (0x80...0x9F).contains($0) ||
        (page == 874 && (0xE000...0xF8FF).contains($0)) ||
        (page == 1253 && $0 == 0x00AA)
    }) else { return nil }
    return units
}

internal func decodePropertyListText(_ bytes: UnsafeRawBufferPointer, _ name: String) -> [UInt16]? {
    // The ISO 8859 family shares ASCII, even when ICU has no converter for the part.
    if name.hasPrefix("ISO-8859-"), bytes.allSatisfy({ $0 < 0x80 }) {
        return bytes.map(UInt16.init)
    }
    var status = U_ZERO_ERROR
    guard let converter = swift_ucnv_open(name, &status) else { return nil }
    defer { swift_ucnv_close(converter) }
    swift_ucnv_setToUCallBack(converter, swift_UCNV_TO_U_CALLBACK_STOP, nil, nil, nil, &status)
    guard status.rawValue <= 0 else { return nil }
    let input = bytes.bindMemory(to: CChar.self)
    guard !input.isEmpty, let start = input.baseAddress else { return [] }
    let end = start + input.count
    var source: UnsafePointer<CChar>? = start
    var result: [UInt16] = []
    // Keep incomplete multibyte characters and shift state in the same converter.
    let chunk = 4096
    var buffer = [UInt16](repeating: 0, count: min(input.count, chunk))
    repeat {
        let limit = source! + min(end - source!, chunk)
        status = U_ZERO_ERROR
        let written = buffer.withUnsafeMutableBufferPointer { output in
            var target = output.baseAddress
            swift_ucnv_toUnicode(converter, &target, output.baseAddress! + output.count,
                                 &source, limit, nil, limit == end ? 1 : 0, &status)
            return target! - output.baseAddress!
        }
        guard status.rawValue <= 0 || status == U_BUFFER_OVERFLOW_ERROR else { return nil }
        result.append(contentsOf: buffer.prefix(written))
    } while source != end || status == U_BUFFER_OVERFLOW_ERROR
    return result
}
