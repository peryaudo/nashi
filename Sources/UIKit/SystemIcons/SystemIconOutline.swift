// SPDX-License-Identifier: Apache-2.0

/// The outline of one SVG file of the icon set: a view box and one filled path (nonzero rule) of
/// lines and quadratic curves. Anything else in a file is an error, never skipped.
package struct SystemIconOutline: Equatable, Sendable {
    package struct Point: Equatable, Sendable {
        package var x: Double, y: Double
        package init(_ x: Double, _ y: Double) { self.x = x; self.y = y }
    }

    package enum Segment: Equatable, Sendable {
        case move(Point)
        case line(Point)
        case quad(control: Point, end: Point)
        case close
    }

    package struct Malformed: Error, CustomStringConvertible {
        package let description: String
    }

    /// The view box in the file's units, y downward.
    package let minX: Double, minY: Double, width: Double, height: Double
    package let segments: [Segment]

    /// `<svg name="value"...><path d="..."/></svg>`, with a view box or else a width and a height.
    package init(svg: String) throws {
        var text = Substring(svg)
        while text.last?.isWhitespace == true { text.removeLast() }
        guard text.hasPrefix("<svg "), let openEnd = text.firstIndex(of: ">") else {
            throw Malformed(description: "no <svg> element")
        }
        var attributes: [String: String] = [:]
        var rest = text[text.index(text.startIndex, offsetBy: 4)..<openEnd]
        while !rest.isEmpty {
            guard rest.first == " " else { throw Malformed(description: "unreadable attribute of <svg>") }
            rest.removeFirst()
            guard let equals = rest.firstIndex(of: "=") else { throw Malformed(description: "unreadable attribute of <svg>") }
            let name = String(rest[..<equals])
            rest = rest[rest.index(after: equals)...]
            guard rest.first == "\"" else { throw Malformed(description: "unquoted attribute \(name)") }
            rest.removeFirst()
            guard let quote = rest.firstIndex(of: "\""), attributes[name] == nil,
                  ["xmlns", "height", "width", "viewBox"].contains(name) else {
                throw Malformed(description: "unknown, repeated or unterminated attribute \(name)")
            }
            attributes[name] = String(rest[..<quote])
            rest = rest[rest.index(after: quote)...]
        }
        let box: [Double]
        if let viewBox = attributes["viewBox"] {
            box = viewBox.split(separator: " ").compactMap { Double($0) }
        } else {
            box = [0, 0, attributes["width"].flatMap { Double($0) } ?? 0, attributes["height"].flatMap { Double($0) } ?? 0]
        }
        guard box.count == 4, box.allSatisfy(\.isFinite), box[2] > 0, box[3] > 0 else {
            throw Malformed(description: "no usable view box")
        }
        (minX, minY, width, height) = (box[0], box[1], box[2], box[3])
        let body = text[text.index(after: openEnd)...]
        let opening = "<path d=\"", closing = "\"/></svg>"
        guard body.hasPrefix(opening), body.hasSuffix(closing), body.count >= opening.count + closing.count else {
            throw Malformed(description: "the content is not one <path d>")
        }
        segments = try Self.segments(of: body.dropFirst(opening.count).dropLast(closing.count))
    }

    /// Path data with the commands M, L, H, V, Q, T and Z, absolute and relative.
    package static func segments(of data: Substring) throws -> [Segment] {
        let bytes = Array(data.utf8)
        var index = 0
        func skipSeparators() {
            while index < bytes.count, bytes[index] == UInt8(ascii: " ") || bytes[index] == UInt8(ascii: ",") { index += 1 }
        }
        func isDigit(_ offset: Int) -> Bool { offset < bytes.count && (48...57).contains(bytes[offset]) }
        func startsNumber() -> Bool {
            index < bytes.count && (isDigit(index) || bytes[index] == UInt8(ascii: "-") || bytes[index] == UInt8(ascii: "."))
        }
        func number() throws -> Double {
            skipSeparators()
            let start = index
            if index < bytes.count, bytes[index] == UInt8(ascii: "-") { index += 1 }
            var digits = 0
            while isDigit(index) { index += 1; digits += 1 }
            if index < bytes.count, bytes[index] == UInt8(ascii: ".") {
                index += 1
                while isDigit(index) { index += 1; digits += 1 }
            }
            guard digits > 0, let value = Double(String(decoding: bytes[start..<index], as: UTF8.self)), value.isFinite else {
                throw Malformed(description: "no number at byte \(start) of the path data")
            }
            return value
        }

        var segments: [Segment] = []
        var current = Point(0, 0), start = Point(0, 0)
        var control: Point?
        var command: UInt8 = 0
        while true {
            skipSeparators()
            if index == bytes.count { break }
            if !startsNumber() {
                command = bytes[index]
                index += 1
            } else if command == 0 || command == UInt8(ascii: "Z") || command == UInt8(ascii: "z") {
                throw Malformed(description: "numbers without a command in the path data")
            }
            let relative = command >= UInt8(ascii: "a")
            let origin = current
            func point() throws -> Point {
                let x = try number(), y = try number()
                return relative ? Point(origin.x + x, origin.y + y) : Point(x, y)
            }
            let letter = Character(UnicodeScalar(command)).uppercased()
            guard !segments.isEmpty || letter == "M" else { throw Malformed(description: "the path data does not begin with M") }
            var next: Point?
            switch letter {
            case "M":
                current = try point()
                start = current
                segments.append(.move(current))
                // Further pairs of a move are lines.
                command = relative ? UInt8(ascii: "l") : UInt8(ascii: "L")
            case "L":
                current = try point()
                segments.append(.line(current))
            case "H":
                let x = try number()
                current.x = relative ? current.x + x : x
                segments.append(.line(current))
            case "V":
                let y = try number()
                current.y = relative ? current.y + y : y
                segments.append(.line(current))
            case "Q", "T":
                let bend: Point
                if letter == "Q" {
                    bend = try point()
                } else {
                    bend = control.map { Point(2 * current.x - $0.x, 2 * current.y - $0.y) } ?? current
                }
                current = try point()
                next = bend
                segments.append(.quad(control: bend, end: current))
            case "Z":
                current = start
                segments.append(.close)
            default:
                throw Malformed(description: "unsupported path command \(Character(UnicodeScalar(command)))")
            }
            control = next
        }
        guard !segments.isEmpty else { throw Malformed(description: "empty path data") }
        return segments
    }
}
