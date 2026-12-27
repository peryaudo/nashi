// SPDX-License-Identifier: Apache-2.0

// What a text field draws: docs/spec/UIKit/TextInput.md, "Drawing".
import Foundation
import CoreGraphics
internal import NashiRuntime
internal import NashiFontBackend

internal let insertionPointWidth: CGFloat = 2
private let roundedCornerRadius: CGFloat = 6

extension UITextField {
    internal func contentImage(selection: Range<Int>?, editingViews: FieldEditingViews?) -> (image: CGImage, scale: CGFloat)? {
        let size = bounds.size, text = text ?? "", placeholder = placeholder ?? ""
        let showsPlaceholder = text.isEmpty && !placeholder.isEmpty
        let caretTint = hosting == nil && inheritsDefaultTint
            ? UIColor(red: 0.26, green: 0.42, blue: 0.95, alpha: 1) : tintColor
        editingViews?.update(in: bounds, tint: caretTint, selection: selection)
        guard borderStyle != BorderStyle.none || !text.isEmpty || showsPlaceholder || selection != nil else { return nil }
        let scale = window?.screen.scale ?? UIScreen.main.scale
        guard size.width > 0, size.height > 0, bounds.minX.isFinite, bounds.minY.isFinite,
              size.width * scale <= 16_384, size.height * scale <= 16_384 else { return nil }
        let shown = isSecureTextEntry ? String(repeating: "\u{2022}", count: text.count) : text
        let textArea = shown.isEmpty && selection == nil ? CGRect.null : textRect(forBounds: bounds)
        let placeholderArea = showsPlaceholder ? placeholderRect(forBounds: bounds) : .null
        let font = shown.isEmpty && !showsPlaceholder && selection == nil ? nil : self.font
        guard let context = CGContext(data: nil, width: Int((size.width * scale).rounded(.up)),
                                      height: Int((size.height * scale).rounded(.up)), bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { nashiUnimplemented("UITextField drawing") }
        // From here on the context has the bounds' points, y up from the bottom edge.
        context.scaleBy(x: scale, y: scale)
        drawBorder(in: context, size: size)
        let top = bounds.maxY
        func flipped(_ rect: CGRect) -> CGRect {
            CGRect(x: rect.minX - bounds.minX, y: top - rect.maxY, width: rect.width, height: rect.height)
        }
        func usable(_ rect: CGRect) -> Bool {
            !rect.isNull && rect.width > 0 && rect.height > 0 && rect.minX.isFinite && rect.minY.isFinite
                && rect.width.isFinite && rect.height.isFinite
        }
        if let font, font.pointSize.isFinite, font.pointSize > 0 {
            // One line, centered in the rectangle; an overlong one starts at its left edge.
            func draw(_ line: String, in rect: CGRect, font: UIFont, color: UIColor,
                      selected: Range<Int>?, obscured: Bool = false) {
                let area = flipped(rect)
                let count = line.count
                // Masked custom-font runs have tracking between characters and none after the last one.
                let tracking = obscured && hosting != nil && !font.isSystem
                    ? (font.pointSize * 0.4).rounded() / 4 : 0
                func advance(to offset: Int) -> CGFloat {
                    drawnWidth(String(line.prefix(offset)), font: font)
                        + CGFloat(min(offset, max(0, count - 1))) * tracking
                }
                let width = advance(to: count)
                let spare = max(0, area.width - width)
                var x = area.minX
                switch textAlignment {
                case .center: x += spare / 2
                case .right: x += spare
                default: break
                }
                let prefix = selected.map { advance(to: $0.upperBound) }
                // The line shifts left as far as needed to keep the insertion point in view.
                if let prefix { x = min(x, area.maxX - insertionPointWidth - prefix) }
                let baseline = area.midY - (font.ascender + font.descender) / 2
                context.saveGState()
                context.clip(to: area)
                context.saveGState()
                context.setFillColor(color.resolvedColor(with: styleTraits).cgColor)
                context.translateBy(x: x, y: baseline)
                if count > 0 && tracking > 0 {
                    let mark = "\u{2022}"
                    let step = drawnWidth(mark, font: font) + tracking
                    if step > 0 && step.isFinite {
                        for index in 0..<count {
                            let position = x + CGFloat(index) * step
                            if position >= area.maxX { break }
                            if position + step <= area.minX { continue }
                            context.saveGState()
                            context.translateBy(x: CGFloat(index) * step, y: 0)
                            nashiFillText(mark, font: font, in: context, member: "UITextField drawing")
                            context.restoreGState()
                        }
                    }
                } else if !line.isEmpty {
                    nashiFillText(line, font: font, in: context, member: "UITextField drawing")
                }
                context.restoreGState()
                if let selected, let prefix, let editingViews {
                    let origin = bounds.minX + x
                    placeEditingViews(editingViews, selection: selected, in: rect, font: font, scale: scale,
                                      start: origin + advance(to: selected.lowerBound), end: origin + prefix)
                }
                context.restoreGState()
            }
            if showsPlaceholder, usable(placeholderArea) {
                draw(placeholder, in: placeholderArea, font: hosting?.placeholderFont ?? font,
                     color: hosting?.placeholderColor ?? .placeholderText, selected: nil)
            }
            if usable(textArea) {
                draw(shown, in: textArea, font: font, color: textColor ?? .label, selected: selection,
                     obscured: isSecureTextEntry)
            }
        }
        guard let image = context.makeImage() else { nashiUnimplemented("UITextField drawing") }
        return (image, scale)
    }

    private func placeEditingViews(_ views: FieldEditingViews, selection: Range<Int>, in rect: CGRect,
                                   font: UIFont, scale: CGFloat, start: CGFloat, end: CGFloat) {
        views.placeInactiveHandles(in: rect)
        func upToPixel(_ value: CGFloat) -> CGFloat { (value * scale - 0.001).rounded(.up) / scale }
        let hosted = hosting != nil
        let hostedCustomFont = hosted && !font.isSystem
        let line = font.lineHeight
        let gutter = upToPixel(line + (font.isSystem ? 0 : 5 / 3))
        let secureLine = upToPixel(UIFont.systemFont(ofSize: font.pointSize).lineHeight)
        let caretWidth = insertionPointWidth
        let caretX = min(max(end - caretWidth / 2, rect.minX), max(rect.minX, rect.maxX - caretWidth))
        let caretHeight: CGFloat
        let caretTop: CGFloat
        if hostedCustomFont && isSecureTextEntry {
            caretHeight = hasText ? secureLine.rounded(.up) : max(0, line.rounded(.down) - 1)
            caretTop = rect.minY + (hasText ? 1 : 0)
        } else if hostedCustomFont {
            caretHeight = gutter
            caretTop = rect.minY
        } else {
            let extra: CGFloat = borderStyle == .none && !isSecureTextEntry ? 1 : 0
            caretHeight = min(rect.height, gutter.rounded(.up) + extra)
            caretTop = (rect.midY - caretHeight / 2).rounded(.down)
        }
        if selection.isEmpty {
            let left = (caretX * 2).rounded() / 2
            let caret = CGRect(x: left, y: caretTop, width: caretWidth, height: caretHeight)
            let accessoryY = hostedCustomFont && isSecureTextEntry && hasText
                ? caret.maxY + 5 : caretTop + caretHeight.rounded(.up) + 3
            views.placeCaret(caret, accessoryY: accessoryY)
        } else {
            let height: CGFloat
            let top: CGFloat
            if hosted && isSecureTextEntry {
                height = secureLine
                top = rect.minY + 5 / 3
            } else if hostedCustomFont {
                height = upToPixel(line + 4 / 3)
                top = rect.minY
            } else {
                height = gutter
                top = ((caretTop + (caretHeight - height) / 2) * scale + 0.001).rounded(.down) / scale
            }
            let first = max(rect.minX, upToPixel(start))
            let last = max(first, upToPixel(caretX))
            let tint = !hosted && inheritsDefaultTint ? FieldEditingViews.inactiveHandleColor : tintColor
            views.placeHandles(from: first, to: last, top: top, height: height, tint: tint)
        }
    }

    private func drawnWidth(_ line: String, font: UIFont) -> CGFloat {
        (font.runs(line) ?? [(font.face, line)]).reduce(0) {
            $0 + $1.face.drawnAdvance($1.text) * font.pointSize / CGFloat($1.face.units)
        }
    }

    private func drawBorder(in context: CGContext, size: CGSize) {
        func fill(_ color: UIColor, _ rect: CGRect, radius: CGFloat = 0) {
            guard rect.width > 0, rect.height > 0 else { return }
            context.setFillColor(color.resolvedColor(with: styleTraits).cgColor)
            guard radius > 0 else { return context.fill(rect) }
            context.addPath(UIBezierPath(roundedRect: rect, cornerRadius: radius).cgPath)
            context.fillPath()
        }
        // A one point frame as four bars, which leaves the inside as it is.
        func frame(_ color: UIColor) {
            fill(color, CGRect(x: 0, y: 0, width: size.width, height: 1))
            fill(color, CGRect(x: 0, y: size.height - 1, width: size.width, height: 1))
            fill(color, CGRect(x: 0, y: 1, width: 1, height: size.height - 2))
            fill(color, CGRect(x: size.width - 1, y: 1, width: 1, height: size.height - 2))
        }
        switch borderStyle {
        case BorderStyle.none:
            break
        case .line:
            frame(.label)
        case .bezel:
            frame(.systemGray3)
            fill(.systemGray, CGRect(x: 0, y: size.height - 1, width: size.width, height: 1))
            fill(.systemGray, CGRect(x: 0, y: 0, width: 1, height: size.height))
        case .roundedRect:
            drawRoundedFieldBorder(in: context, size: size, inside: backgroundColor ?? .systemBackground, traits: styleTraits)
        default:
            nashiUnimplemented("UITextField.borderStyle")
        }
    }
}

// The rounded style's border and background, of a field and of a vertical field's view.
@MainActor internal func drawRoundedFieldBorder(in context: CGContext, size: CGSize, inside: UIColor,
                                                traits: UITraitCollection) {
    func fill(_ color: UIColor, _ rect: CGRect, radius: CGFloat) {
        guard rect.width > 0, rect.height > 0 else { return }
        context.setFillColor(color.resolvedColor(with: traits).cgColor)
        context.addPath(UIBezierPath(roundedRect: rect, cornerRadius: radius).cgPath)
        context.fillPath()
    }
    let rect = CGRect(origin: .zero, size: size)
    fill(.systemGray4, rect, radius: roundedCornerRadius)
    fill(inside, rect.insetBy(dx: 1, dy: 1), radius: roundedCornerRadius - 1)
}

// Nashi-owned Swift ABI entry point for the hosted search field in SwiftUI.
@_silgen_name("_NashiSetFieldContentHosted")
@usableFromInline
@MainActor
internal func nashiSetFieldContentHosted(_ field: UITextField) {
    field.isContentHosted = true
}
