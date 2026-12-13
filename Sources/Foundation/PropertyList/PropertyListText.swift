// SPDX-License-Identifier: Apache-2.0
// PropertyList.md R8, R10, S16, N16, N22. Decode a declared legacy encoding across the whole
// document, rejecting invalid sequences instead of inserting replacement characters.

internal import _FoundationICU
internal import NashiRuntime
import Glibc

internal func decodePropertyListText(_ bytes: UnsafeRawBufferPointer, codePage page: Int) -> [UInt16]? {
    switch page {
    case 1257:
        // Preserve ICU's Baltic mappings. N22 records U+0081 on this page.
        return decodePropertyListText(bytes, "windows-\(page)")
    case 1255, 1258:
        // Keep Hebrew and Vietnamese combining marks separate. Reject ICU's
        // C1 substitutions for unassigned bytes (N22, N23).
        guard let units = decodePropertyListText(bytes, "windows-\(page)"),
              !units.contains(where: { (0x80...0x9F).contains($0) }) else { return nil }
        return units
    default:
        break
    }
    // These single-byte pages produce one BMP character per assigned byte.
    // glibc's mappings reject holes that ICU fills even with the STOP callback.
    guard !bytes.isEmpty else { return [] }
    guard let converter = iconv_open("UTF-16LE", "CP\(page)"),
          converter != UnsafeMutableRawPointer(bitPattern: -1) else {
        nashiUnimplemented("PropertyListSerialization.propertyList(from:options:format:)")
    }
    defer { iconv_close(converter) }
    var source = UnsafeMutablePointer(mutating: bytes.bindMemory(to: CChar.self).baseAddress)
    var remaining = bytes.count
    var units = [UInt16](repeating: 0, count: bytes.count)
    let converted = units.withUnsafeMutableBufferPointer { buffer in
        buffer.withMemoryRebound(to: CChar.self) { output in
            var target = output.baseAddress
            var space = output.count
            return iconv(converter, &source, &remaining, &target, &space) == 0 && remaining == 0 && space == 0
        }
    }
    return converted ? units : nil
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
