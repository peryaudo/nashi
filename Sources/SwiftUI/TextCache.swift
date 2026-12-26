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

    subscript(key: Key) -> Value? { values[key] }

    /// Records a value that was made outside the store: making one may ask the store again.
    mutating func keep(_ value: Value, for key: Key, holding cost: Int) {
        held += cost + 1
        if held > capacity {
            values.removeAll()
            held = cost + 1
        }
        values[key] = value
    }
}

/// The font a text is set in, the size its tracking is for and the face asked for. The key holds the font
/// and the face, so that neither's identity passes to another object while it is in a store.
internal struct TextFaceKey: Hashable {
    let font: UIFont
    let tracked: CGFloat?
    let face: FontFace

    init(font: UIFont, face: FontFace) {
        (self.font, self.face) = (font, face)
        tracked = nashiTrackedSize(font)
    }

    static func == (left: Self, right: Self) -> Bool {
        left.face === right.face && left.tracked == right.tracked && left.font.isEqual(right.font)
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(tracked)
        hasher.combine(ObjectIdentifier(face))
        hasher.combine(font.hash)
    }
}

/// Every input of `Text.layout`. The offer is taken as `layoutKey` has it; the other numbers are compared
/// by their bits, so that a NaN finds its own answer.
internal struct TextLayoutKey: Hashable {
    let text: [UInt8]
    let set: TextFaceKey
    let offer: [CGFloat]
    let numbers: [UInt64]
    let limits: [Int?]
    let alignment: TextAlignment
    let direction: LayoutDirection
    let truncation: Text.TruncationMode
    let locale: String

    init(_ text: String, font: UIFont, face: FontFace, proposal: CGSize, alignment: TextAlignment,
         direction: LayoutDirection, modifiers: TextLayoutModifiers, scale: CGFloat) {
        // By code units: canonically equivalent strings are equal but not shown alike.
        self.text = Array(text.utf8)
        set = TextFaceKey(font: font, face: face)
        offer = layoutKey(proposal)
        numbers = [modifiers.spacing, modifiers.scaleFactor, modifiers.kerning, scale].map { Double($0).bitPattern }
        limits = [modifiers.lineLimit, modifiers.lineFloor]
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

/// A line under or through a text as it is painted: its `NSUnderlineStyle` bits and its own color,
/// nil where it takes the text's.
internal struct TextDecorationKey: Hashable {
    let bits: Int
    let color: CGColor?

    @MainActor init?(_ decoration: TextLineDecoration?, environment: EnvironmentValues) {
        guard let decoration, decoration.isActive else { return nil }
        bits = decoration.pattern.bits
        color = decoration.color.map { environment.resolved($0.uiColor).cgColor }
    }
}

/// Every input of the picture of a text of one style: its layout's, where its rect lies against the part
/// shown, that part's size, the color and the lines under and through it.
internal struct TextPictureKey: Hashable {
    let layout: TextLayoutKey
    let numbers: [UInt64]
    let color: CGColor
    let lines: [TextDecorationKey?]

    init(_ layout: TextLayoutKey, rect: CGRect, visible: CGRect, color: CGColor, lines: [TextDecorationKey?]) {
        self.layout = layout
        numbers = Self.placing(rect, visible: visible)
        self.color = color
        self.lines = lines
    }

    /// What a picture of the part `visible` of a text in `rect` takes from the two rects.
    static func placing(_ rect: CGRect, visible: CGRect) -> [UInt64] {
        [rect.minX - visible.minX, visible.minY - rect.minY, visible.width, visible.height]
            .map { Double($0).bitPattern }
    }
}

/// Every input of a text's picture painted over with a gradient: the picture, the gradient and where
/// its unit points lie against the part shown.
internal struct TextGradientKey: Hashable {
    let mask: UIImage
    let paint: GradientPaint
    let numbers: [UInt64]

    init(_ mask: UIImage, paint: GradientPaint, visible: CGRect, mapping: CGRect) {
        self.mask = mask
        self.paint = paint
        numbers = [mapping.minX - visible.minX, mapping.minY - visible.minY, mapping.width, mapping.height]
            .map { Double($0).bitPattern }
    }
}

@MainActor internal final class TextStores {
    var layouts = TextStore<TextLayoutKey, TextLayoutResult>(capacity: 1 << 20)
    var widths = TextStore<TextWidthKey, CGFloat>(capacity: 1 << 20)
    var pictures = TextStore<TextPictureKey, UIImage?>(capacity: 1 << 26)
    var gradients = TextStore<TextGradientKey, UIImage?>(capacity: 1 << 26)
}

@MainActor internal enum TextCache {
    private static let stores = TextStores()

    /// The value of `key` in `store`, made and kept where the store has none.
    static func value<Key: Hashable, Value>(_ key: Key, in store: ReferenceWritableKeyPath<TextStores, TextStore<Key, Value>>,
                                            holding cost: Int, make: () -> Value) -> Value {
        if let value = stores[keyPath: store][key] { return value }
        let value = make()
        stores[keyPath: store].keep(value, for: key, holding: cost)
        return value
    }
}
