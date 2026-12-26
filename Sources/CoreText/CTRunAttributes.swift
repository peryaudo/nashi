// SPDX-License-Identifier: Apache-2.0

// The attribute dictionaries of glyph runs: docs/spec/CoreText/Runs.md.
import CoreGraphics
import Foundation
internal import NashiFontBackend

/// The dictionary a run answers: what the string holds, with the font that lays it out.
internal final class RunAttributes: Equatable {
    let values: [String: Any]

    init(_ values: [String: Any]) { self.values = values }

    /// Numbers are equal by value, whatever their type.
    static func == (lhs: RunAttributes, rhs: RunAttributes) -> Bool {
        func number(_ value: Any) -> Double? {
            if let value = value as? NSNumber { return value.doubleValue }
            if let value = value as? CGFloat { return Double(value) }
            if let value = value as? Float { return Double(value) }
            return nil
        }
        if lhs === rhs { return true }
        guard lhs.values.count == rhs.values.count else { return false }
        return lhs.values.allSatisfy { key, value in
            guard let other = rhs.values[key] else { return false }
            if let value = number(value) { return value == number(other) }
            if let value = value as? AnyHashable { return value == other as? AnyHashable }
            return (value as AnyObject) === (other as AnyObject)
        }
    }

    /// The dictionary with another font in the place of its own.
    func taking(_ font: CTFont) -> RunAttributes {
        var values = values
        values[kCTFontAttributeName as String] = font
        return RunAttributes(values)
    }

    /// The dictionary of glyphs that another face serves than the font's own.
    func served(by face: FontFace) -> RunAttributes {
        let key = kCTFontAttributeName as String
        guard let font = values[key] as? CTFont, font.face !== face else { return self }
        return taking(font.served(by: face))
    }
}

internal extension CTFont {
    func served(by other: FontFace) -> CTFont {
        other === face ? self : CTFont(face: other, size: size, matrix: matrix)
    }
}

/// One dictionary for each UTF-16 unit of `text`; `attributes` has the font of each.
internal func runAttributes(_ text: NSAttributedString, _ attributes: [LineAttributes]) -> [RunAttributes] {
    var units: [RunAttributes] = []
    while units.count < text.length {
        var range = NSRange(location: 0, length: 0)
        let given = text.attributes(at: units.count, effectiveRange: &range)
        var values: [String: Any] = [:]
        for (key, value) in given { values[key.rawValue] = value }
        let key = kCTFontAttributeName as String
        if !(values[key] is CTFont) { values[key] = attributes[units.count].font }
        let shared = RunAttributes(values)
        units += repeatElement(shared, count: max(1, NSMaxRange(range) - units.count))
    }
    return units
}
