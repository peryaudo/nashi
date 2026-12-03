// SPDX-License-Identifier: Apache-2.0
// Conversion between UTF-16 text and bytes in the eleven encodings of
// https://developer.apple.com/documentation/foundation/nsstringencoding that the area declares.
// What each conversion accepts, writes and drops is the oracle's answer
// (docs/spec/Foundation/NSString.md, O-L, O-E and A2 to A5, A23 to A25).

internal import NashiRuntime

enum StringEncoding {
    case ascii, utf8, latin1, macRoman
    /// `bigEndian` is nil for the constant that names no byte order.
    case utf16(bigEndian: Bool?)
    case utf32(bigEndian: Bool?)

    /// The encoding a constant names; any other value is an encoding that is not implemented.
    init(_ value: UInt, for api: String) {
        switch value {
        case 1: self = .ascii
        case 4: self = .utf8
        case 5: self = .latin1
        case 30: self = .macRoman
        case 10: self = .utf16(bigEndian: nil)
        case 0x9000_0100: self = .utf16(bigEndian: true)
        case 0x9400_0100: self = .utf16(bigEndian: false)
        case 0x8C00_0100: self = .utf32(bigEndian: nil)
        case 0x9800_0100: self = .utf32(bigEndian: true)
        case 0x9C00_0100: self = .utf32(bigEndian: false)
        default: nashiUnimplemented(api)
        }
    }

    var isUnicode: Bool {
        switch self {
        case .utf8, .utf16, .utf32: return true
        default: return false
        }
    }
}

private let macOSRomanBytes: [UInt16: UInt8] = {
    var table: [UInt16: UInt8] = [0x2126: 0xBD]
    for (offset, unit) in macOSRomanHighUnits.enumerated() {
        table[unit] = UInt8(0x80 + offset)
    }
    return table
}()

/// The code units the bytes stand for, or nil where they are not text in the encoding.
func decodeText(_ bytes: UnsafeRawBufferPointer, _ encoding: StringEncoding) -> [UInt16]? {
    switch encoding {
    case .ascii, .latin1:
        return bytes.map { UInt16($0) }
    case .macRoman:
        return bytes.map { $0 < 0x80 ? UInt16($0) : macOSRomanHighUnits[Int($0) - 0x80] }
    case .utf8:
        guard let text = String(validating: bytes, as: UTF8.self) else {
            return nil
        }
        var units = Array(text.utf16)
        if units.first == 0xFEFF {
            units.removeFirst()
        }
        return units
    case .utf16(let order):
        guard bytes.count != 1 else {
            return nil
        }
        var bigEndian = order ?? true
        var index = 0
        if order == nil && bytes.count >= 2 {
            if bytes[0] == 0xFE && bytes[1] == 0xFF {
                index = 2
            } else if bytes[0] == 0xFF && bytes[1] == 0xFE {
                bigEndian = false
                index = 2
            }
        }
        var units: [UInt16] = []
        while index + 1 < bytes.count {
            let first = UInt16(bytes[index]), second = UInt16(bytes[index + 1])
            units.append(bigEndian ? first << 8 | second : second << 8 | first)
            index += 2
        }
        return units
    case .utf32(let order):
        guard bytes.count == 0 || bytes.count >= 4 else {
            return nil
        }
        func value(at index: Int, bigEndian: Bool) -> UInt32 {
            let b = (0..<4).map { UInt32(bytes[index + $0]) }
            return bigEndian ? b[0] << 24 | b[1] << 16 | b[2] << 8 | b[3] : b[3] << 24 | b[2] << 16 | b[1] << 8 | b[0]
        }
        var bigEndian = order ?? true
        var index = 0
        if order == nil && bytes.count >= 4 {
            if value(at: 0, bigEndian: true) == 0xFEFF {
                index = 4
            } else if value(at: 0, bigEndian: false) == 0xFEFF {
                bigEndian = false
                index = 4
            }
        }
        var units: [UInt16] = []
        while index + 3 < bytes.count {
            let scalar = value(at: index, bigEndian: bigEndian)
            guard scalar <= 0x10FFFF, !(scalar >= 0xD800 && scalar <= 0xDFFF) else {
                return nil
            }
            appendUnits(of: scalar, to: &units)
            index += 4
        }
        return units
    }
}

/// The bytes of the text in the encoding, with a byte-order mark where `external` asks for the
/// form `data(using:)` gives; nil where the text cannot be written and `lossy` is false.
func encodeText(_ units: [UInt16], _ encoding: StringEncoding, lossy: Bool, external: Bool) -> [UInt8]? {
    var bytes: [UInt8] = []
    switch encoding {
    case .ascii, .latin1, .macRoman:
        var index = 0
        while index < units.count {
            let unit = units[index]
            var step = 1
            if unit < 0x80 {
                bytes.append(UInt8(unit))
            } else if case .latin1 = encoding, unit < 0x100 {
                bytes.append(UInt8(unit))
            } else if case .macRoman = encoding, let byte = macOSRomanBytes[unit] {
                bytes.append(byte)
            } else if !lossy {
                return nil
            } else if case .ascii = encoding {
                let current = scalar(in: units, at: index)
                step = current.count
                bytes.append(contentsOf: current.count == 2 ? [0x3F] : lossyASCIIBytes[unit] ?? [0x3F])
            } else if unit != 0xFEFF {
                bytes.append(0x3F)
            }
            index += step
        }
    case .utf8:
        var index = 0
        while index < units.count {
            let current = scalar(in: units, at: index)
            guard let scalar = Unicode.Scalar(current.value) else {
                return nil
            }
            bytes.append(contentsOf: Array(String(scalar).utf8))
            index += current.count
        }
    case .utf16(let order):
        let bigEndian = order ?? false
        if order == nil && external {
            bytes = [0xFF, 0xFE]
        }
        for unit in units {
            let high = UInt8(unit >> 8), low = UInt8(unit & 0xFF)
            bytes.append(contentsOf: bigEndian ? [high, low] : [low, high])
        }
    case .utf32(let order):
        let bigEndian = order ?? false
        if order == nil && external {
            bytes = [0xFF, 0xFE, 0, 0]
        }
        var index = 0
        while index < units.count {
            let current = scalar(in: units, at: index)
            var value = current.value
            if Unicode.Scalar(value) == nil {
                guard lossy else {
                    return nil
                }
                value = 0x3F
            }
            let b = [UInt8(value >> 24), UInt8((value >> 16) & 0xFF), UInt8((value >> 8) & 0xFF), UInt8(value & 0xFF)]
            bytes.append(contentsOf: bigEndian ? b : b.reversed())
            index += current.count
        }
    }
    return bytes
}
