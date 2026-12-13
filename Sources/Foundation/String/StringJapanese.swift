// SPDX-License-Identifier: Apache-2.0
// Shift JIS and Japanese EUC by the tables the oracle recorded (StringJapaneseTables.swift;
// docs/spec/Foundation/String.md, E15).

/// One of the two Japanese encodings: what each byte and each pair of bytes reads as, and the
/// bytes each code unit is written as.
struct JapaneseTable {
    private var singles: [UInt8: UInt16] = [:]
    private var pairs: [UInt16: UInt16] = [:]
    private var written: [UInt16: [UInt8]] = [:]

    static let shiftJIS = JapaneseTable(decoding: shiftJISDecodingText, encoding: shiftJISEncodingText)
    static let japaneseEUC: JapaneseTable = {
        var table = JapaneseTable(decoding: japaneseEUCDecodingText, encoding: japaneseEUCEncodingText)
        // E15: the JIS rows ignore the trail's high bit. The other two rows use all 256 trails.
        for (code, unit) in table.pairs {
            table.pairs[code & ~0x80] = unit
        }
        for trail in UInt16(0)...0xFF {
            table.pairs[0x8E00 | trail] = 0xFEC0 + trail
            table.pairs[0xA000 | trail] = 0x00A9
        }
        return table
    }()

    private init(decoding: String, encoding: String) {
        for line in decoding.split(separator: "\n") {
            let parts = line.split(separator: ":")
            let code = UInt16(parts[0], radix: 16)!
            let values = Array(parts[1].utf8)
            for offset in 0..<(values.count / 4) {
                let digits = String(decoding: values[(offset * 4)..<(offset * 4 + 4)], as: UTF8.self)
                guard let unit = UInt16(digits, radix: 16) else {
                    continue
                }
                if parts[0].count == 2 {
                    singles[UInt8(code) + UInt8(offset)] = unit
                } else {
                    pairs[code + UInt16(offset)] = unit
                }
            }
        }
        for entry in encoding.split(whereSeparator: { $0 == ";" || $0 == "\n" }) {
            let parts = entry.split(separator: ":")
            let digits = Array(parts[1].utf8)
            written[UInt16(parts[0], radix: 16)!] = stride(from: 0, to: digits.count, by: 2).map {
                UInt8(String(decoding: digits[$0..<($0 + 2)], as: UTF8.self), radix: 16)!
            }
        }
    }

    /// The code units of the bytes: a byte that reads as a character alone is that character,
    /// any other starts a pair with the byte after it; nil where a byte or pair is no text.
    func decode(_ bytes: UnsafeRawBufferPointer) -> [UInt16]? {
        var units: [UInt16] = []
        var index = 0
        while index < bytes.count {
            if let unit = singles[bytes[index]] {
                units.append(unit)
                index += 1
            } else if index + 1 < bytes.count, let unit = pairs[UInt16(bytes[index]) << 8 | UInt16(bytes[index + 1])] {
                units.append(unit)
                index += 2
            } else {
                return nil
            }
        }
        return units
    }

    /// The bytes of the code units; a unit the table does not write (each half of a surrogate
    /// pair among them) is a question mark when `lossy` and makes the result nil otherwise.
    func encode(_ units: [UInt16], lossy: Bool) -> [UInt8]? {
        var bytes: [UInt8] = []
        var remaining = units[...]
        let voicingMarks: ClosedRange<UInt16> = 0x3099...0x309A
        if lossy, let first = remaining.first, voicingMarks.contains(first) {
            // A leading mark is replaced on its own. The rest of the initial run
            // shares a replacement in both Japanese encodings (String.md).
            remaining.removeFirst()
            bytes.append(0x3F)
            if let next = remaining.first, voicingMarks.contains(next) {
                remaining = remaining.drop(while: voicingMarks.contains)
                bytes.append(0x3F)
            }
        }
        while let unit = remaining.popFirst() {
            if let mark = remaining.first, voicingMarks.contains(mark), !voicingMarks.contains(unit) {
                remaining.removeFirst()
                let afterMarks = remaining.drop(while: voicingMarks.contains)
                let baseBytes = written[unit]
                // String.md: a canonical pair can encode, but trailing voicing marks
                // cause that conversion to fail. An unencodable base has its own replacement.
                if let composed = ICU.composed(UInt32(unit), UInt32(mark)),
                   let composedUnit = UInt16(exactly: composed), let composedBytes = written[composedUnit] {
                    guard afterMarks.startIndex == remaining.startIndex else { return nil }
                    bytes += composedBytes
                } else {
                    guard lossy else { return nil }
                    if baseBytes == nil {
                        bytes.append(0x3F)
                    }
                    bytes.append(0x3F)
                }
                remaining = afterMarks
            } else if let unitBytes = written[unit] {
                bytes += unitBytes
            } else if lossy {
                bytes.append(0x3F)
            } else {
                return nil
            }
        }
        return bytes
    }
}
