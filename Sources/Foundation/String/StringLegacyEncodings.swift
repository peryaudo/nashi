// SPDX-License-Identifier: Apache-2.0
// Legacy string conversions use the toolchain's ICU (String.md, ADR-0156).

internal import _FoundationICU

enum ICUStringEncoding: String {
    case macRoman = "macintosh"
    case windows1252 = "windows-1252"
    case shiftJIS = "Shift_JIS"
    case japaneseEUC = "EUC-JP"

    var maximumBytesPerUnit: Int {
        var status = U_ZERO_ERROR
        guard let converter = swift_ucnv_open(rawValue, &status) else {
            preconditionFailure("The toolchain's ICU is missing the \(rawValue) converter")
        }
        defer { swift_ucnv_close(converter) }
        return Int(swift_ucnv_getMaxCharSize(converter))
    }

    func decode(_ bytes: UnsafeRawBufferPointer) -> [UInt16]? {
        guard let units = decodeICUText(bytes, encoding: rawValue) else { return nil }
        // ICU maps unassigned Windows-1252 bytes to C1 controls. String rejects
        // unassigned bytes (String memo, Windows-1252 single-byte sweep).
        if self == .windows1252, units.contains(where: Self.isC1Control) {
            return nil
        }
        return units
    }

    func encode(_ units: [UInt16], lossy: Bool) -> [UInt8]? {
        var status = U_ZERO_ERROR
        guard let converter = swift_ucnv_open(rawValue, &status) else { return nil }
        defer { swift_ucnv_close(converter) }
        if !lossy || self == .windows1252 || self == .macRoman {
            swift_ucnv_setFromUCallBack(converter, swift_UCNV_FROM_U_CALLBACK_STOP, nil, nil, nil, &status)
        }
        guard status.rawValue <= 0, let count = Int32(exactly: units.count) else { return nil }
        guard count > 0 else { return [] }
        if lossy, self == .windows1252 || self == .macRoman {
            // Foundation writes one question mark per unencodable UTF-16 unit (String.md E6, NSString.md A5).
            var bytes: [UInt8] = []
            bytes.reserveCapacity(units.count)
            for var unit in units {
                if self == .windows1252, Self.isC1Control(unit) {
                    bytes.append(UInt8(ascii: "?"))
                    continue
                }
                var byte: CChar = 0
                status = U_ZERO_ERROR
                let written = swift_ucnv_fromUChars(converter, &byte, 1, &unit, 1, &status)
                if status == U_INVALID_CHAR_FOUND || status == U_ILLEGAL_CHAR_FOUND || status == U_TRUNCATED_CHAR_FOUND {
                    bytes.append(UInt8(ascii: "?"))
                } else if status.rawValue > 0 {
                    return nil
                } else if written == 1 {
                    bytes.append(UInt8(bitPattern: byte))
                } else if self == .macRoman {
                    bytes.append(UInt8(ascii: "?"))
                }
            }
            return bytes
        }
        if self == .windows1252, units.contains(where: Self.isC1Control) { return nil }
        let size = swift_ucnv_fromUChars(converter, nil, 0, units, count, &status)
        guard size >= 0, status == U_BUFFER_OVERFLOW_ERROR || status.rawValue <= 0 else { return nil }
        if self == .macRoman, size != count { return nil }
        status = U_ZERO_ERROR
        var bytes = [UInt8](repeating: 0, count: Int(size))
        let written = bytes.withUnsafeMutableBufferPointer { output in
            output.withMemoryRebound(to: CChar.self) {
                swift_ucnv_fromUChars(converter, $0.baseAddress, size, units, count, &status)
            }
        }
        guard status.rawValue <= 0, written == size else { return nil }
        return bytes
    }

    private static func isC1Control(_ unit: UInt16) -> Bool {
        (0x80...0x9F).contains(unit)
    }
}

/// Decode the whole buffer with ICU, rejecting malformed or unmappable input.
func decodeICUText(_ bytes: UnsafeRawBufferPointer, encoding name: String) -> [UInt16]? {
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
