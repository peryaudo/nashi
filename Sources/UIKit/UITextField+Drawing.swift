// SPDX-License-Identifier: Apache-2.0

// What a text field draws: docs/spec/UIKit/TextInput.md, "Drawing".
import Foundation
import CoreGraphics
internal import NashiRuntime
internal import NashiFontBackend

internal let insertionPointWidth: CGFloat = 2
private let roundedCornerRadius: CGFloat = 5
// The dots of a secure field, in parts of the font size: one dot a character, in the middle of its
// pitch, its center above the baseline. Each dot begins on a whole pixel.
private let secureDotDiameter: CGFloat = 0.412
private let secureDotPitch: CGFloat = 0.611
private let secureDotRise: CGFloat = 0.345

// A field's picture and, apart from it, the dots of a secure one, which `drawHierarchy` leaves out.
internal struct UITextFieldPicture {
    let image: CGImage
    let dots: CGImage?
    let scale: CGFloat
}

extension UITextField {
    internal func secureInsertionOffset(at point: CGPoint, count: Int, selectionEnd: Int) -> Int? {
        guard count > 0, let font, font.pointSize.isFinite, font.pointSize > 0 else { return nil }
        let rect = textRect(forBounds: bounds)
        let scale = window?.screen.scale ?? UIScreen.main.scale
        let pitch = secureDotPitch * font.pointSize
        let left = rect.minX - bounds.minX
        let right = left + rect.width
        let hit = point.x - bounds.minX
        guard rect.contains(point), left.isFinite, right.isFinite, hit.isFinite,
              scale.isFinite, scale > 0, (CGFloat(count) * pitch * scale).isFinite else { return nil }
        let advance = secureDotOffset(selectionEnd, pitch: pitch, scale: scale)
        let origin = lineOrigin(left: left, width: rect.width, advance: CGFloat(count) * pitch, prefix: advance)
        var lower = 0
        var upper = count
        while lower < upper {
            let middle = lower + (upper - lower) / 2
            let center = origin + secureDotOffset(middle, pitch: pitch, scale: scale) + pitch / 2
            if hit < center { upper = middle }
            else { lower = middle + 1 }
        }
        return lower
    }

    private func lineOrigin(left: CGFloat, width: CGFloat, advance: CGFloat, prefix: CGFloat?) -> CGFloat {
        let spare = max(0, width - advance)
        let x: CGFloat
        switch textAlignment {
        case .center: x = left + spare / 2
        case .right: x = left + spare
        default: x = left
        }
        // Keep the insertion point inside the text rectangle.
        return prefix.map { min(x, left + width - insertionPointWidth - $0) } ?? x
    }

    private func secureDotOffset(_ index: Int, pitch: CGFloat, scale: CGFloat) -> CGFloat {
        (CGFloat(index) * pitch * scale).rounded(.down) / scale
    }

    private func insertionAdvance(_ offset: Int, in line: String, secure: Bool,
                                  font: UIFont, scale: CGFloat) -> CGFloat {
        if secure { return secureDotOffset(offset, pitch: secureDotPitch * font.pointSize, scale: scale) }
        return drawnWidth(String(line.prefix(offset)), font: font)
    }

    private func insertionLineHeight(_ font: UIFont, scale: CGFloat) -> CGFloat {
        ((font.lineHeight + 5 / 3) * scale - 0.001).rounded(.up) / scale
    }

    private func insertionLeft(at end: CGFloat, in area: CGRect) -> CGFloat {
        min(max(end - insertionPointWidth / 2, area.minX), max(area.minX, area.maxX - insertionPointWidth))
    }

    internal func insertionRect(at offset: Int, scrollTo selectionOffset: Int?) -> CGRect {
        let area = textRect(forBounds: bounds)
        let scale = window?.screen.scale ?? UIScreen.main.scale
        guard let font, font.pointSize.isFinite, font.pointSize > 0,
              !area.isNull, area.width.isFinite, area.height.isFinite,
              scale.isFinite, scale > 0 else { return .null }
        let line = text ?? ""
        let secure = isSecureTextEntry
        let width = secure ? CGFloat(line.count) * secureDotPitch * font.pointSize : drawnWidth(line, font: font)
        let advance = insertionAdvance(offset, in: line, secure: secure, font: font, scale: scale)
        let prefix = selectionOffset.map { insertionAdvance($0, in: line, secure: secure, font: font, scale: scale) }
        let x = lineOrigin(left: area.minX, width: area.width, advance: width, prefix: prefix) + advance
        let lineHeight = insertionLineHeight(font, scale: scale)
        guard x.isFinite, lineHeight.isFinite else { return .null }
        let height = min(area.height, lineHeight)
        let left = insertionLeft(at: x, in: area) - area.minX
        return CGRect(x: (left * scale).rounded() / scale,
                      y: (((area.height - height) * scale / 2) + 0.001).rounded(.down) / scale,
                      width: insertionPointWidth, height: height)
    }

    internal func contentImage(selection: Range<Int>?, editingViews: FieldEditingViews?) -> UITextFieldPicture? {
        let size = bounds.size, text = text ?? "", placeholder = placeholder ?? ""
        let showsPlaceholder = text.isEmpty && !placeholder.isEmpty
        let caretTint = hosting == nil && inheritsDefaultTint
            ? UIColor(red: 0.26, green: 0.42, blue: 0.95, alpha: 1) : tintColor
        editingViews?.update(in: bounds, tint: caretTint, selection: selection)
        guard borderStyle != BorderStyle.none || !text.isEmpty || showsPlaceholder || selection != nil else { return nil }
        let scale = window?.screen.scale ?? UIScreen.main.scale
        guard size.width > 0, size.height > 0, bounds.minX.isFinite, bounds.minY.isFinite,
              size.width * scale <= 16_384, size.height * scale <= 16_384 else { return nil }
        // The number of dots, or nil for a field that shows its text.
        let secured = isSecureTextEntry ? text.count : nil
        let shown = isSecureTextEntry ? "" : text
        let textArea = text.isEmpty && selection == nil ? CGRect.null : textRect(forBounds: bounds)
        let placeholderArea = showsPlaceholder ? placeholderRect(forBounds: bounds) : .null
        let font = text.isEmpty && !showsPlaceholder && selection == nil ? nil : self.font
        // A context with the bounds' points, y up from the bottom edge.
        func canvas() -> CGContext {
            guard let context = CGContext(data: nil, width: Int((size.width * scale).rounded(.up)),
                                          height: Int((size.height * scale).rounded(.up)), bitsPerComponent: 8,
                                          bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { nashiUnimplemented("UITextField drawing") }
            context.scaleBy(x: scale, y: scale)
            return context
        }
        let context = canvas()
        var dots: CGContext?
        drawBorder(in: context, size: size, scale: scale)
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
            func draw(_ line: String, dotCount: Int?, in rect: CGRect, font: UIFont, color: UIColor, selected: Range<Int>?) {
                let area = flipped(rect)
                let pitch = secureDotPitch * font.pointSize
                // Where the pitch of a dot begins: whole pixels on from the first, rounded down.
                func dotPlace(_ index: Int) -> CGFloat { secureDotOffset(index, pitch: pitch, scale: scale) }
                func advance(to offset: Int) -> CGFloat {
                    insertionAdvance(offset, in: line, secure: dotCount != nil, font: font, scale: scale)
                }
                let width = dotCount.map { CGFloat($0) * pitch } ?? drawnWidth(line, font: font)
                let prefix = selected.map { advance(to: $0.upperBound) }
                let x = lineOrigin(left: area.minX, width: area.width, advance: width, prefix: prefix)
                let baseline = area.midY - (font.ascender + font.descender) / 2
                context.saveGState()
                context.clip(to: area)
                context.saveGState()
                context.setFillColor(color.resolvedColor(with: styleTraits).cgColor)
                context.translateBy(x: x, y: baseline)
                if !line.isEmpty { nashiFillText(line, font: font, in: context, member: "UITextField drawing") }
                context.restoreGState()
                if let dotCount, dotCount > 0 {
                    let layer = canvas(), diameter = secureDotDiameter * font.pointSize
                    layer.clip(to: area)
                    layer.setFillColor(color.resolvedColor(with: styleTraits).cgColor)
                    // Only the dots that reach into the area: a text may be far longer than the field.
                    let first = Int(min(CGFloat(dotCount), max(0, ((area.minX - x) / pitch).rounded(.down))))
                    let end = Int(min(CGFloat(dotCount), max(0, ((area.maxX - x) / pitch).rounded(.up))))
                    for index in first..<max(first, end) {
                        layer.fillEllipse(in: CGRect(x: x + dotPlace(index) + (pitch - diameter) / 2,
                                                     y: baseline + secureDotRise * font.pointSize - diameter / 2, width: diameter, height: diameter))
                    }
                    dots = layer
                }
                if let selected, let prefix, let editingViews {
                    let origin = bounds.minX + x
                    placeEditingViews(editingViews, selection: selected, in: rect, font: font, scale: scale,
                                      start: origin + advance(to: selected.lowerBound), end: origin + prefix)
                }
                context.restoreGState()
            }
            if showsPlaceholder, usable(placeholderArea) {
                draw(placeholder, dotCount: nil, in: placeholderArea, font: hosting?.placeholderFont ?? font,
                     color: hosting?.placeholderColor ?? .placeholderText, selected: nil)
            }
            if usable(textArea) {
                draw(shown, dotCount: secured, in: textArea, font: font, color: textColor ?? .label, selected: selection)
            }
        }
        func picture(_ context: CGContext) -> CGImage {
            guard let image = context.makeImage() else { nashiUnimplemented("UITextField drawing") }
            return image
        }
        return UITextFieldPicture(image: picture(context), dots: dots.map(picture), scale: scale)
    }

    private func placeEditingViews(_ views: FieldEditingViews, selection: Range<Int>, in rect: CGRect,
                                   font: UIFont, scale: CGFloat, start: CGFloat, end: CGFloat) {
        views.placeInactiveHandles(in: rect)
        func upToPixel(_ value: CGFloat) -> CGFloat { (value * scale - 0.001).rounded(.up) / scale }
        let hosted = hosting != nil
        let hostedCustomFont = hosted && !font.isSystem
        let line = font.lineHeight
        let gutter = upToPixel(line + (font.isSystem ? 0 : 5 / 3))
        let caretWidth = insertionPointWidth
        let caretX = insertionLeft(at: end, in: rect)
        let caretHeight: CGFloat
        let caretTop: CGFloat
        if hostedCustomFont {
            caretHeight = gutter
            caretTop = borderStyle == .roundedRect
                ? (rect.midY - caretHeight / 2).rounded(.down)
                : rect.minY
        } else {
            let extra: CGFloat = borderStyle == .none && !isSecureTextEntry ? 1 : 0
            caretHeight = min(rect.height, gutter.rounded(.up) + extra)
            caretTop = (rect.midY - caretHeight / 2).rounded(.down)
        }
        if selection.isEmpty {
            let left = (caretX * 2).rounded() / 2
            let vertical = insertionViewGeometry(in: rect, font: font, scale: scale,
                                                 fallback: (caretTop, caretHeight))
            let caret = CGRect(x: left, y: vertical.top, width: caretWidth, height: vertical.height)
            views.placeCaret(caret, accessoryY: caret.minY + caret.height.rounded(.up) + 3)
        } else {
            let top = hostedCustomFont ? caretTop
                : ((caretTop + (caretHeight - gutter) / 2) * scale + 0.001).rounded(.down) / scale
            let first = max(rect.minX, upToPixel(start))
            let last = max(first, upToPixel(caretX))
            let tint = !hosted && inheritsDefaultTint ? FieldEditingViews.inactiveHandleColor : tintColor
            views.placeHandles(from: first, to: last, top: top, height: gutter, tint: tint)
        }
    }

    private func insertionViewGeometry(in rect: CGRect, font: UIFont, scale: CGFloat,
                                       fallback: (top: CGFloat, height: CGFloat)) -> (top: CGFloat, height: CGFloat) {
        guard hosting != nil, !isSecureTextEntry else { return fallback }
        if borderStyle == .roundedRect {
            if font.isSystem {
                let height = min(rect.height, max(26, insertionLineHeight(font, scale: scale).rounded(.up)))
                return ((rect.midY - height / 2).rounded(.down), height)
            }
            let line = font.lineHeight + 5 / 3
            let halfHeight = (line / 2).rounded(.up)
            let height = min(rect.height, 2 * halfHeight)
            return (max(rect.minY, rect.midY.rounded(.down) - height / 2), height)
        }
        if borderStyle == .none, font.isSystem {
            let line = insertionLineHeight(font, scale: scale)
            return (rect.minY, min(rect.height, line))
        }
        return fallback
    }

    private func drawnWidth(_ line: String, font: UIFont) -> CGFloat {
        (font.runs(line) ?? [(font.face, line)]).reduce(0) {
            $0 + $1.face.drawnAdvance($1.text) * font.pointSize / CGFloat($1.face.units)
        }
    }

    private func drawBorder(in context: CGContext, size: CGSize, scale: CGFloat) {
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
            drawRoundedFieldBorder(in: context, size: size, scale: scale, inside: backgroundColor,
                                   enabled: isEnabled, traits: styleTraits)
        default:
            nashiUnimplemented("UITextField.borderStyle")
        }
    }
}

// The rounded style's border and background, of a field and of a vertical field's view. The line is
// one pixel of the screen: inside the edge for a field, centered on it for a vertical field
// (SwiftUI/TextFields/look_rounded_border_vertical).
@MainActor internal func drawRoundedFieldBorder(in context: CGContext, size: CGSize, scale: CGFloat,
                                                inside: UIColor?, enabled: Bool, vertical: Bool = false,
                                                traits: UITraitCollection) {
    let rect = CGRect(origin: .zero, size: size), line = 1 / scale
    func path(_ rect: CGRect, radius: CGFloat) -> CGPath {
        UIBezierPath(roundedRect: rect, cornerRadius: radius).cgPath
    }
    func fill(_ color: UIColor, _ rect: CGRect, radius: CGFloat) {
        guard rect.width > 0, rect.height > 0 else { return }
        context.setFillColor(color.resolvedColor(with: traits).cgColor)
        context.addPath(path(rect, radius: radius))
        context.fillPath()
    }
    // The gray that lies `level` of the way from the style's background to its label color.
    func gray(_ level: CGFloat) -> UIColor {
        UIColor(white: traits.userInterfaceStyle == .dark ? level : 1 - level, alpha: 1)
    }
    func background(_ rect: CGRect, radius: CGFloat) {
        fill(inside ?? .systemBackground, rect, radius: radius)
        // A disabled field's own background is shaded a little.
        if inside == nil && !enabled {
            fill(UIColor(white: traits.userInterfaceStyle == .dark ? 1 : 0, alpha: 5.0 / 255), rect, radius: radius)
        }
    }
    if vertical {
        background(rect, radius: roundedCornerRadius)
        guard rect.width > 0, rect.height > 0 else { return }
        // Translucent, so each half of the line takes its shade from what lies under it
        // (SwiftUI/TextFields/look_rounded_border_vertical_disabled_dark).
        let dark = traits.userInterfaceStyle == .dark
        context.setStrokeColor((dark ? UIColor(red: 84.0 / 255, green: 84.0 / 255, blue: 88.0 / 255, alpha: 0.6)
            : UIColor(red: 60.0 / 255, green: 60.0 / 255, blue: 67.0 / 255, alpha: 0.29)).cgColor)
        context.setLineWidth(line)
        context.addPath(path(rect, radius: roundedCornerRadius))
        context.strokePath()
    } else {
        fill(gray(enabled ? 0.2 : 48.0 / 255), rect, radius: roundedCornerRadius)
        background(rect.insetBy(dx: line, dy: line), radius: roundedCornerRadius - line)
    }
}

// Nashi-owned Swift ABI entry point for the hosted search field in SwiftUI.
@_silgen_name("_NashiSetFieldContentHosted")
@usableFromInline
@MainActor
internal func nashiSetFieldContentHosted(_ field: UITextField) {
    field.isContentHosted = true
}
