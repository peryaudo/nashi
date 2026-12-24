// SPDX-License-Identifier: Apache-2.0

// What a text field draws: docs/spec/UIKit/TextInput.md, "Drawing". The border and the
// insertion point have a plausible look of our own (ADR-0301).
import Foundation
import CoreGraphics
internal import NashiRuntime
internal import NashiFontBackend

private let insertionPointWidth: CGFloat = 2
private let roundedCornerRadius: CGFloat = 6

extension UITextField {
    // The field's picture and its scale, or nil when there is nothing to draw. `cursor` is the
    // insertion point's place in the text while the field is first responder.
    internal func contentImage(cursor: Int?) -> (image: CGImage, scale: CGFloat)? {
        let size = bounds.size, text = text ?? "", placeholder = placeholder ?? ""
        let showsPlaceholder = text.isEmpty && !placeholder.isEmpty
        guard borderStyle != BorderStyle.none || !text.isEmpty || showsPlaceholder || cursor != nil else { return nil }
        let scale = window?.screen.scale ?? UIScreen.main.scale
        guard size.width > 0, size.height > 0, bounds.minX.isFinite, bounds.minY.isFinite,
              size.width * scale <= 16_384, size.height * scale <= 16_384 else { return nil }
        let shown = isSecureTextEntry ? String(repeating: "\u{2022}", count: text.count) : text
        let textArea = shown.isEmpty && cursor == nil ? CGRect.null : textRect(forBounds: bounds)
        let placeholderArea = showsPlaceholder ? placeholderRect(forBounds: bounds) : .null
        let font = shown.isEmpty && !showsPlaceholder && cursor == nil ? nil : self.font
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
            func draw(_ line: String, in rect: CGRect, font: UIFont, color: UIColor, caret: Int?) {
                let area = flipped(rect)
                let width = drawnWidth(line, font: font)
                let spare = max(0, area.width - width)
                var x = area.minX
                switch textAlignment {
                case .center: x += spare / 2
                case .right: x += spare
                default: break
                }
                let prefix = caret.map { drawnWidth(String(line.prefix($0)), font: font) }
                // The line shifts left as far as needed to keep the insertion point in view.
                if let prefix { x = min(x, area.maxX - insertionPointWidth - prefix) }
                let baseline = area.midY - (font.ascender + font.descender) / 2
                context.saveGState()
                context.clip(to: area)
                context.saveGState()
                context.setFillColor(color.resolvedColor(with: styleTraits).cgColor)
                context.translateBy(x: x, y: baseline)
                if !line.isEmpty { nashiFillText(line, font: font, in: context, member: "UITextField drawing") }
                context.restoreGState()
                if let prefix {
                    context.setFillColor(tintColor.resolvedColor(with: styleTraits).cgColor)
                    let caretX = min(max(x + prefix, area.minX), area.maxX - insertionPointWidth)
                    context.fill(CGRect(x: caretX, y: baseline + font.descender,
                                        width: insertionPointWidth, height: font.lineHeight))
                }
                context.restoreGState()
            }
            if showsPlaceholder, usable(placeholderArea) {
                draw(placeholder, in: placeholderArea, font: hosting?.placeholderFont ?? font,
                     color: hosting?.placeholderColor ?? .placeholderText, caret: nil)
            }
            if usable(textArea) {
                draw(shown, in: textArea, font: font, color: textColor ?? .label, caret: cursor)
            }
        }
        guard let image = context.makeImage() else { nashiUnimplemented("UITextField drawing") }
        return (image, scale)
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
