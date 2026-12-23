// SPDX-License-Identifier: Apache-2.0
// What the interpreter knows of a value of a probe: where the pixels in it come from.

/// Where the numbers of a value come from. A value may have several of these.
struct Flags: OptionSet {
    let rawValue: Int
    /// Pixels read after a JPEG was decoded.
    static let jpeg = Flags(rawValue: 1)
    /// Pixels of any other origin: a drawing, a list of bytes, a picture that was never a JPEG.
    static let other = Flags(rawValue: 2)
    /// Numbers that are no pixels: sizes, counts, strides, kinds, and whatever is not known.
    static let plain = Flags(rawValue: 4)
    /// Numbers the source writes out, which may scale or offset a pixel.
    static let constant = Flags(rawValue: 8)
    /// The numbers a buffer is made with before it is filled, which are none of its pixels once it is.
    static let blank = Flags(rawValue: 16)
    static let pixels: Flags = [.jpeg, .other]
}

/// The file format of a value that holds a picture file.
struct Format: OptionSet {
    let rawValue: Int
    static let jpeg = Format(rawValue: 1)
    static let other = Format(rawValue: 2)
}

/// A mutable object of the probe: a context's pixels, a source's or a buffer's file.
final class Cell {
    var value = Value()
}

/// A part of a string: its text, or nil for a part not known.
typealias Pattern = [String?]

struct Value {
    var flags: Flags = []
    var format: Format = []
    /// The pixels a picture file was written from.
    var content: Flags = []
    var cells: [Cell] = []
    /// The buffers a destination writes to, with the format it writes.
    var targets: [(cell: Cell, format: Format)] = []
    var strings: [Pattern] = []
    var functions: [Function] = []
    var isContext = false
    /// A view or a layer: its cells hold the pixels of what it shows.
    var isView = false
    /// A pointer or buffer, which code not known may write through.
    var isBuffer = false
    var isCollection = false

    static var plain: Value { Value(flags: .plain) }

    static func text(_ text: String) -> Value {
        var value = Value.plain
        value.strings = [[text]]
        return value
    }

    static func pixelData(_ flags: Flags) -> Value {
        Value(flags: flags)
    }

    static func file(_ format: Format, content: Flags) -> Value {
        Value(flags: .plain, format: format, content: content)
    }

    mutating func merge(_ other: Value) {
        flags.formUnion(other.flags)
        format.formUnion(other.format)
        content.formUnion(other.content)
        for cell in other.cells where !cells.contains(where: { $0 === cell }) { cells.append(cell) }
        for target in other.targets where !targets.contains(where: { $0.cell === target.cell && $0.format == target.format }) {
            targets.append(target)
        }
        for string in other.strings where !strings.contains(string) && strings.count < 24 { strings.append(string) }
        for function in other.functions where !functions.contains(where: { $0.body.id == function.body.id }) {
            functions.append(function)
        }
        isContext = isContext || other.isContext
        isView = isView || other.isView
        isBuffer = isBuffer || other.isBuffer
        isCollection = isCollection || other.isCollection
    }

    /// This value with what its mutable objects hold now.
    var resolved: Value {
        var seen: [Cell] = []
        var result = self
        var queue = cells
        while let cell = queue.popLast() {
            if seen.contains(where: { $0 === cell }) { continue }
            seen.append(cell)
            var held = cell.value
            queue += held.cells
            held.cells = []
            result.merge(held)
        }
        return result
    }

    var pixels: Flags { resolved.flags.intersection(.pixels) }

    /// The origin of the pixels that decoding this file gives.
    var decoded: Flags {
        let file = resolved
        var result: Flags = []
        if file.format.contains(.jpeg) { result.insert(.jpeg) }
        if file.format.contains(.other) { result.formUnion(file.content.isEmpty ? .other : file.content) }
        if file.format.isEmpty { result = .other }
        return result
    }

    /// The origin of the pixels of this value taken as a picture.
    var picture: Flags {
        if !resolved.format.isEmpty { return decoded }
        return pixels.isEmpty ? .other : pixels
    }

    /// The values of an expression's parts when they make one value of another kind (a number from
    /// bytes, a picture from a picture): a number the source writes out drops out beside pixels,
    /// unless a list is put together. A size or a count stays, and makes the value no pixel.
    static func combined(_ values: [Value], keepingPlain: Bool = false) -> Value {
        var result = Value()
        for var value in values {
            // Put beside another value, a buffer nothing was written into is the numbers it was made with.
            if values.count > 1 && value.flags.contains(.blank) {
                value.flags.remove(.blank)
                if value.pixels.isEmpty { value.flags.insert(.constant) }
            }
            result.merge(value)
        }
        // What is made of pointers is a pointer only where it is made one.
        if values.count > 1 { result.isBuffer = false }
        if !keepingPlain, !result.pixels.isEmpty { result.flags.remove(.constant) }
        if !keepingPlain && result.flags.isEmpty && result.pixels.isEmpty && !values.isEmpty { result.flags = .plain }
        return result
    }
}
