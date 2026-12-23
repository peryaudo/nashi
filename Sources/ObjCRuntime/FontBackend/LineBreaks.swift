// SPDX-License-Identifier: Apache-2.0

internal import _FoundationICU
internal import CNashiICULink

/// The UTF-16 offsets of `text` at which ICU allows a line to break, its two ends included.
/// Nil when ICU cannot analyze the text.
public func lineBreakOffsets(_ text: String) -> Set<Int>? {
    let units = Array(text.utf16)
    guard let length = Int32(exactly: units.count) else { return nil }
    return units.withUnsafeBufferPointer { buffer -> Set<Int>? in
        var status = U_ZERO_ERROR
        guard let iterator = swift_ubrk_open(UBRK_LINE, "root", buffer.baseAddress, length, &status),
              status.rawValue <= 0 else { return nil }
        defer { swift_ubrk_close(iterator) }
        var offsets: Set<Int> = []
        var offset = swift_ubrk_first(iterator)
        while offset != UBRK_DONE {
            offsets.insert(Int(offset))
            offset = swift_ubrk_next(iterator)
        }
        return offsets
    }
}
