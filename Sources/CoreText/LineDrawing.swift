// SPDX-License-Identifier: Apache-2.0

// Declarations from docs/spec/CoreText/LineDrawing.md.
import CoreGraphics
import Foundation
internal import NashiRuntime

public typealias UniChar = UInt16

public var kCTForegroundColorAttributeName: CFString { nashiUnimplemented("kCTForegroundColorAttributeName") }
public var kCTForegroundColorFromContextAttributeName: CFString {
    nashiUnimplemented("kCTForegroundColorFromContextAttributeName")
}

public func CTLineDraw(_ line: CTLine, _ context: CGContext) {
    nashiUnimplemented("CTLineDraw(_:_:)")
}

public func CTFrameDraw(_ frame: CTFrame, _ context: CGContext) {
    nashiUnimplemented("CTFrameDraw(_:_:)")
}

public func CTFontDrawGlyphs(
    _ font: CTFont, _ glyphs: UnsafePointer<CGGlyph>, _ positions: UnsafePointer<CGPoint>, _ count: Int,
    _ context: CGContext
) {
    nashiUnimplemented("CTFontDrawGlyphs(_:_:_:_:_:)")
}

public func CTFontCreatePathForGlyph(
    _ font: CTFont, _ glyph: CGGlyph, _ matrix: UnsafePointer<CGAffineTransform>?
) -> CGPath? {
    nashiUnimplemented("CTFontCreatePathForGlyph(_:_:_:)")
}

public func CTFontGetGlyphsForCharacters(
    _ font: CTFont, _ characters: UnsafePointer<UniChar>, _ glyphs: UnsafeMutablePointer<CGGlyph>, _ count: CFIndex
) -> Bool {
    nashiUnimplemented("CTFontGetGlyphsForCharacters(_:_:_:_:)")
}
