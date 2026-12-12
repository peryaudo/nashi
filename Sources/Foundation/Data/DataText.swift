// SPDX-License-Identifier: Apache-2.0
// The texts of https://developer.apple.com/documentation/foundation/nsdata/description and of
// `debugDescription` (docs/spec/Foundation/ValueClasses.md, G12), which DataSupport.m answers with.

import FoundationEssentials

/// The bytes at the positions as hexadecimal digits in groups of four bytes, each group followed
/// by a space.
private func groups(_ bytes: UnsafeRawBufferPointer, _ positions: Range<Int>) -> String {
    var text = ""
    for (index, position) in positions.enumerated() {
        text += digits(bytes[position])
        if index % 4 == 3 {
            text += " "
        }
    }
    return text
}

private func digits(_ byte: UInt8) -> String {
    (byte < 16 ? "0" : "") + String(byte, radix: 16)
}

private func buffer(_ data: NSData) -> UnsafeRawBufferPointer {
    let length = data.length
    return UnsafeRawBufferPointer(start: length == 0 ? nil : data.bytes, count: length)
}

/// The length and the bytes; of more than 24 bytes the first 16 and the last 8 in groups.
@_cdecl("_NashiDataDescription")
internal func dataDescription(_ data: NSData) -> NSString {
    let bytes = buffer(data)
    let count = bytes.count
    let shown = count > 24 ? groups(bytes, 0..<16) + "... " + groups(bytes, (count - 8)..<count) : bytes.map(digits).joined()
    return "{length = \(count), bytes = 0x\(shown)}"._bridgeToObjectiveC()
}

/// Every byte, in groups.
@_cdecl("_NashiDataDebugDescription")
internal func dataDebugDescription(_ data: NSData) -> NSString {
    let bytes = buffer(data)
    var text = groups(bytes, 0..<bytes.count)
    if text.last == " " {
        text.removeLast()
    }
    return "<\(text)>"._bridgeToObjectiveC()
}
