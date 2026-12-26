// SPDX-License-Identifier: Apache-2.0
// What measuring and painting a text answered, kept by every input it was made of. One layout pass asks
// for a text many times over, and a screen that changes asks again for all that did not.

import UIKit
internal import NashiFontBackend

/// Entries up to a total cost, in the characters or bytes they hold; a full store starts over.
internal struct TextStore<Key: Hashable, Value> {
    private var values: [Key: Value] = [:]
    private var held = 0
    private let capacity: Int

    init(capacity: Int) { self.capacity = capacity }

    mutating func value(for key: Key, holding cost: Int, make: () -> Value) -> Value {
        if let value = values[key] { return value }
        let value = make()
        held += cost + 1
        if held > capacity {
            values.removeAll()
            held = cost + 1
        }
        values[key] = value
        return value
    }
}

/// The font a text is set in and the face asked for. The key holds both, so that neither's identity
/// passes to another object while it is in a store.
internal struct TextFaceKey: Hashable {
    let font: UIFont
    let face: FontFace

    static func == (left: Self, right: Self) -> Bool { left.face === right.face && left.font.isEqual(right.font) }
    func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(face))
        hasher.combine(font.hash)
    }
}

/// Every input of `Text.layout`. Lengths are compared by their bits, so that an offer without a
/// length, which is NaN, finds its own answer.
internal struct TextLayoutKey: Hashable {
    let text: [UInt8]
    let set: TextFaceKey
    let numbers: [UInt64]
    let alignment: TextAlignment
    let direction: LayoutDirection
    let truncation: Text.TruncationMode
    let locale: String

    init(_ text: String, font: UIFont, face: FontFace, proposal: CGSize, alignment: TextAlignment,
         direction: LayoutDirection, modifiers: TextLayoutModifiers, scale: CGFloat) {
        // By code units: canonically equivalent strings are equal but not shown alike.
        self.text = Array(text.utf8)
        set = TextFaceKey(font: font, face: face)
        numbers = [proposal.width, proposal.height, modifiers.spacing, modifiers.scaleFactor, modifiers.kerning, scale]
            .map { Double($0).bitPattern }
            + [modifiers.lineLimit, modifiers.lineFloor].map { $0.map { UInt64(bitPattern: Int64($0)) &+ 1 } ?? 0 }
        self.alignment = alignment
        self.direction = direction
        truncation = modifiers.truncation
        locale = modifiers.locale.identifier
    }
}

/// A line measured on its own, without kerning or tabs.
internal struct TextWidthKey: Hashable {
    let text: [UInt8]
    let set: TextFaceKey
}

/// Every input of the picture of a text without a line under or through it: its layout's, where its rect
/// lies against the part shown, that part's size and the color.
internal struct TextPictureKey: Hashable {
    let layout: TextLayoutKey
    let numbers: [UInt64]
    let color: CGColor

    init(_ layout: TextLayoutKey, rect: CGRect, visible: CGRect, color: CGColor) {
        self.layout = layout
        numbers = [rect.minX - visible.minX, visible.minY - rect.minY, visible.width, visible.height]
            .map { Double($0).bitPattern }
        self.color = color
    }
}

@MainActor internal enum TextCache {
    static var layouts = TextStore<TextLayoutKey, TextLayoutResult>(capacity: 1 << 20)
    static var widths = TextStore<TextWidthKey, CGFloat>(capacity: 1 << 20)
    static var pictures = TextStore<TextPictureKey, UIImage?>(capacity: 1 << 26)
}
