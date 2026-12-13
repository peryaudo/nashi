// SPDX-License-Identifier: Apache-2.0
// The size and alignment of the type an Objective-C type encoding names, by the codes of
// https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/ObjCRuntimeGuide/Articles/ocrtTypeEncodings.html
// with the sizes of a 64-bit program: the scalars, pointers, arrays, structures and unions.
// A string that is no encoding, holds a code the page does not list, or names a type without a
// constant length (`v`, a bit field, a structure given by its name alone) has no layout.

internal enum TypeEncoding {
    internal struct Layout: Equatable {
        var size: Int
        var alignment: Int
        var containsPointer = false
    }

    /// The layout of the one type `encoding` names, or nil.
    internal static func layout(of encoding: UnsafePointer<CChar>) -> Layout? {
        var reader = Reader(next: UnsafeRawPointer(encoding).assumingMemoryBound(to: UInt8.self))
        guard let layout = reader.type(), reader.peek == 0 else {
            return nil
        }
        return layout
    }

    // NSCoding.md D6, Y5. Even a pointer within an aggregate is process-local.
    internal static func codingSize(of encoding: UnsafePointer<CChar>) -> Int {
        guard let layout = layout(of: encoding) else { fatalError("Invalid Objective-C type encoding") }
        guard !layout.containsPointer else { fatalError("Cannot archive pointer values by copying bytes") }
        return layout.size
    }

    // NSGetSizeAndAlignment consumes just the first type of a sequence.
    static func read(_ encoding: UnsafePointer<CChar>) -> (Layout, UnsafePointer<CChar>) {
        var reader = Reader(next: UnsafeRawPointer(encoding).assumingMemoryBound(to: UInt8.self))
        guard let layout = reader.type() else { fatalError("Invalid Objective-C type encoding") }
        return (layout, UnsafeRawPointer(reader.next).assumingMemoryBound(to: CChar.self))
    }

    private static let pointer = Layout(size: MemoryLayout<UnsafeRawPointer>.size,
                                        alignment: MemoryLayout<UnsafeRawPointer>.alignment, containsPointer: true)

    private struct Reader {
        var next: UnsafePointer<UInt8>

        var peek: UInt8 { next.pointee }

        mutating func take() -> UInt8 {
            let byte = next.pointee
            if byte != 0 {
                next += 1
            }
            return byte
        }

        /// The method qualifiers the page lists, which change no layout.
        mutating func skipQualifiers() {
            while "rnNoORV".utf8.contains(peek) {
                next += 1
            }
        }

        /// A name between quotation marks, as the encoding of an instance variable carries.
        mutating func skipQuoted() -> Bool {
            guard peek == UInt8(ascii: "\"") else {
                return true
            }
            next += 1
            while peek != UInt8(ascii: "\"") {
                guard take() != 0 else {
                    return false
                }
            }
            next += 1
            return true
        }

        /// One type with a constant length.
        mutating func type() -> Layout? {
            skipQualifiers()
            switch take() {
            case UInt8(ascii: "c"), UInt8(ascii: "C"), UInt8(ascii: "B"):
                return Layout(size: 1, alignment: 1)
            case UInt8(ascii: "s"), UInt8(ascii: "S"):
                return Layout(size: 2, alignment: 2)
            case UInt8(ascii: "i"), UInt8(ascii: "I"), UInt8(ascii: "l"), UInt8(ascii: "L"), UInt8(ascii: "f"):
                return Layout(size: 4, alignment: 4)
            case UInt8(ascii: "q"), UInt8(ascii: "Q"), UInt8(ascii: "d"):
                return Layout(size: 8, alignment: 8)
            case UInt8(ascii: "*"), UInt8(ascii: "#"), UInt8(ascii: ":"):
                return TypeEncoding.pointer
            case UInt8(ascii: "@"):
                if peek == UInt8(ascii: "?") {
                    next += 1
                }
                return skipQuoted() ? TypeEncoding.pointer : nil
            case UInt8(ascii: "^"):
                return pointee() ? TypeEncoding.pointer : nil
            case UInt8(ascii: "["):
                var count = 0
                guard peek >= UInt8(ascii: "0"), peek <= UInt8(ascii: "9") else {
                    return nil
                }
                while peek >= UInt8(ascii: "0"), peek <= UInt8(ascii: "9") {
                    let (product, overflow) = count.multipliedReportingOverflow(by: 10)
                    guard !overflow else {
                        return nil
                    }
                    count = product + Int(take() - UInt8(ascii: "0"))
                }
                guard let element = type(), take() == UInt8(ascii: "]") else {
                    return nil
                }
                let (size, overflow) = element.size.multipliedReportingOverflow(by: count)
                return overflow ? nil : Layout(size: size, alignment: element.alignment, containsPointer: element.containsPointer)
            case UInt8(ascii: "{"):
                return aggregate(closing: UInt8(ascii: "}"), overlapping: false)
            case UInt8(ascii: "("):
                return aggregate(closing: UInt8(ascii: ")"), overlapping: true)
            default:
                return nil
            }
        }

        /// The fields of a structure or a union after its opening bracket: a name, `=`, and
        /// the types. Fields follow one another at their alignment in a structure and lie on
        /// one another in a union; the whole is a multiple of the widest alignment.
        mutating func aggregate(closing: UInt8, overlapping: Bool) -> Layout? {
            while peek != UInt8(ascii: "=") {
                guard peek != closing, take() != 0 else {
                    return nil
                }
            }
            next += 1
            var size = 0
            var alignment = 1
            var containsPointer = false
            while peek != closing {
                guard skipQuoted(), let field = type() else {
                    return nil
                }
                alignment = Swift.max(alignment, field.alignment)
                containsPointer = containsPointer || field.containsPointer
                if overlapping {
                    size = Swift.max(size, field.size)
                } else {
                    let (end, overflow) = TypeEncoding.rounded(size, to: field.alignment).addingReportingOverflow(field.size)
                    guard !overflow else {
                        return nil
                    }
                    size = end
                }
            }
            next += 1
            return Layout(size: TypeEncoding.rounded(size, to: alignment), alignment: alignment, containsPointer: containsPointer)
        }

        /// What a pointer points to, which needs no length: any type, `v`, `?`, or a
        /// structure or union named without its fields.
        mutating func pointee() -> Bool {
            skipQualifiers()
            switch peek {
            case UInt8(ascii: "v"), UInt8(ascii: "?"):
                next += 1
                return true
            case UInt8(ascii: "{"), UInt8(ascii: "("):
                let closing = peek == UInt8(ascii: "{") ? UInt8(ascii: "}") : UInt8(ascii: ")")
                var named = next + 1
                while named.pointee != UInt8(ascii: "="), named.pointee != closing {
                    guard named.pointee != 0 else {
                        return false
                    }
                    named += 1
                }
                if named.pointee == closing {
                    next = named + 1
                    return true
                }
                return type() != nil
            case UInt8(ascii: "^"):
                next += 1
                return pointee()
            default:
                return type() != nil
            }
        }
    }

    private static func rounded(_ offset: Int, to alignment: Int) -> Int {
        (offset + alignment - 1) / alignment * alignment
    }
}

// https://developer.apple.com/documentation/foundation/nsgetsizeandalignment(_:_:_:)
public func NSGetSizeAndAlignment(_ typePtr: UnsafePointer<CChar>, _ sizep: UnsafeMutablePointer<Int>?,
                                  _ alignp: UnsafeMutablePointer<Int>?) -> UnsafePointer<CChar> {
    let (layout, next) = TypeEncoding.read(typePtr)
    sizep?.pointee = layout.size
    alignp?.pointee = layout.alignment
    return next
}
