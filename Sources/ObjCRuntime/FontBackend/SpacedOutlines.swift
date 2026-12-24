// SPDX-License-Identifier: Apache-2.0

import CoreGraphics

extension FontFace {
    /// The contours of `text` and their advance, in font units, with `spacing` added after every
    /// character. The text is shaped as a whole, so that its glyphs keep their order, forms and
    /// pair kerning; a glyph's own cluster moves as one.
    public func spacedOutlines(_ text: String, spacing: CGFloat, member: String)
        -> (commands: [(UInt8, [CGPoint])], advance: CGFloat) {
        guard spacing != 0 else { return (outlines(text), measure(text, member: member).0) }
        var commands: [(UInt8, [CGPoint])] = []
        var pen: CGFloat = 0
        func place(_ added: [(UInt8, [CGPoint])], at origin: CGPoint) {
            commands += added.map { kind, points in (kind, points.map { CGPoint(x: $0.x + origin.x, y: $0.y + origin.y) }) }
        }
        if let parts = digitParts(text) {
            for part in parts {
                let drawn = part.face.spacedOutlines(part.text, spacing: spacing, member: member)
                place(drawn.commands, at: CGPoint(x: pen, y: 0))
                pen += drawn.advance
            }
            return (commands, pen)
        }
        let glyphs = shape(text, member: member)
        // How many characters begin in each cluster, by the UTF-16 offset that names it.
        let clusters = Set(glyphs.map(\.cluster)).sorted()
        var characters: [Int: Int] = [:]
        var offset = 0, index = 0
        for character in text {
            while index + 1 < clusters.count && clusters[index + 1] <= offset { index += 1 }
            if index < clusters.count { characters[clusters[index], default: 0] += 1 }
            offset += character.utf16.count
        }
        for (position, glyph) in glyphs.enumerated() {
            place(outline(glyph.glyph), at: CGPoint(x: pen + glyph.offset.x, y: glyph.offset.y))
            pen += glyph.advance
            if position + 1 == glyphs.count || glyphs[position + 1].cluster != glyph.cluster {
                pen += spacing * CGFloat(characters[glyph.cluster] ?? 0)
            }
        }
        return (commands, pen)
    }
}
