// SPDX-License-Identifier: Apache-2.0

import Foundation
import UIKit
import CoreGraphics
internal import NashiFontBackend

internal import NashiRuntime

@_silgen_name("_NashiFillGlyphOutlines")
private func nashiFillGlyphOutlines(_ context: CGContext, _ commands: [(UInt8, [CGPoint])])

/// Whether the content is at the elevated interface level, as in a sheet.
private enum ElevatedLevelKey: EnvironmentKey {
    static let defaultValue = false
}

/// Whether the view is in an item of a navigation bar under the dark style.
internal enum DarkBarItemKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// A dynamic color as it looks in this environment's color scheme.
    internal func resolved(_ color: UIColor) -> UIColor {
        color.resolvedColor(with: colorTraits)
    }

    /// The traits that decide how a dynamic color looks here (docs/spec/UIKit/ElevatedLevel.md).
    internal var colorTraits: UITraitCollection {
        UITraitCollection { traits in
            traits.userInterfaceStyle = colorScheme == .dark ? .dark : .light
            traits.userInterfaceLevel = self[ElevatedLevelKey.self] ? .elevated : .base
        }
    }

    // An entry is written only where the level differs from the one taken over.
    internal mutating func take(level elevated: Bool) {
        if self[ElevatedLevelKey.self] != elevated { self[ElevatedLevelKey.self] = elevated }
    }

    /// The color of content drawn in its own style over the environment's, else in the level its place gives.
    internal func foregroundColor(own: ForegroundPaint? = nil) -> UIColor {
        let outer = foregroundPaint
        switch own?.over(outer) ?? outer ?? .level(0) {
        case let .color(color): return resolved(color.uiColor)
        case .tint: return tintColor ?? resolved(.systemBlue)
        case .gradient: nashiUnimplemented("View.foregroundStyle(_:)")
        case let .faded(color, level): return faded(foregroundColor(own: color), level: level)
        case let .level(level):
            if level == 0, outer == nil, own == nil, let content = buttonContent {
                if let text = content.text { return text }
                if let member = content.unrecordedTitle { nashiUnimplemented(member) }
            }
            // A list's header starts one label level below other content.
            // A dark bar's label is a little short of white (SwiftUI/SystemFont/dark_navigation_bar_points).
            let label = self[DarkBarItemKey.self] ? UIColor(white: 243.0 / 255, alpha: 1) : .label
            return levelColor(level + listLabelLevel, label: label)
        }
    }
}

@_silgen_name("_NashiTrackedSize")
internal func nashiTrackedSize(_ font: UIFont) -> CGFloat?

/// How often the glyphs of a text have been painted, for the tests of what is kept.
@MainActor package var nashiTextPaintings = 0

/// A text's size, its lines in their frames, the font they are set in, whether any is cut and each
/// line's width without its trailing spaces.
internal typealias TextLayoutResult = (size: CGSize, lines: [(String, CGRect)], font: UIFont, truncated: Bool, shownWidths: [CGFloat])

extension Text {
    internal func resolvedContent(in environment: EnvironmentValues) -> String {
        if var resource {
            resource.locale = environment.locale
            return String(localized: resource)
        }
        if let rich = richContent(in: environment) { return rich }
        guard let localized else { return content }
        let format = translatedFormat(localized, in: environment)
        guard !localized.arguments.isEmpty else { return format }
        return String(format: format, locale: environment.locale, arguments: localized.arguments)
    }

    internal func translatedFormat(_ localized: LocalizedStringKey, in environment: EnvironmentValues) -> String {
        let resource = LocalizedStringResource(String.LocalizationValue(localized.key), table: table,
                                               locale: environment.locale, bundle: bundle ?? .main)
        let translated = String(localized: resource)
        return translated.isEmpty ? localized.key : translated
    }

    internal func resolvedFont(in environment: EnvironmentValues) -> (font: UIFont, face: FontFace) {
        let font = (selectedFont ?? environment.font) ?? environment.buttonContent?.font ?? environment.listDefaultFont
        return styling.over(environment.textStyling).applied(to: font, weight: weight).resolved(environment.sizeCategory)
    }

    @MainActor internal static func measure(_ text: String, font: UIFont, face: FontFace, proposal: CGSize,
                                            alignment: TextAlignment, direction: LayoutDirection,
                                            modifiers: TextLayoutModifiers = .init()) -> CGSize {
        NashiCostParts.measure(.textMeasure) {
            layout(text, font: font, face: face, proposal: proposal, alignment: alignment, direction: direction, modifiers: modifiers).size
        }
    }

    // A named face falls back to the system font's Latin face, then both to its cascade. A
    // character's face is found once, however often the lines that hold it are measured.
    @MainActor static func runs(_ text: String, font: UIFont, face: FontFace) -> [(face: FontFace, text: String)]? {
        let bold = font.fontDescriptor.symbolicTraits.contains(.traitBold)
        let tracked = nashiTrackedSize(font)
        func found(_ character: Character) -> FontFace? {
            let key = FallbackKey(face: ObjectIdentifier(face), bold: bold, tracked: tracked, character: character)
            if let known = fallbackFaces[key] { return known.chosen }
            let chosen = face.runs(String(character), then: [{ bold ? SystemFontFaces.bold : SystemFontFaces.regular }]
                                   + SystemFontFaces.cascade(bold: bold, systemSize: tracked)) {
                [$0.precomposedStringWithCanonicalMapping, $0.decomposedStringWithCanonicalMapping]
            }?.first?.face
            if let chosen { fallbackFaces[key] = (face, chosen) }
            return chosen
        }
        var runs: [(face: FontFace, text: String)] = []
        for character in text {
            guard let selected = found(character) else { return nil }
            if runs.last?.face === selected {
                runs[runs.count - 1].text.append(character)
            } else {
                runs.append((selected, String(character)))
            }
        }
        return runs.isEmpty ? [(face, text)] : runs
    }

    @MainActor static func layout(_ text: String, font: UIFont, face: FontFace, proposal: CGSize,
                                          alignment: TextAlignment, direction: LayoutDirection,
                                          modifiers: TextLayoutModifiers = .init()) -> TextLayoutResult {
        let cost = NashiCostParts.begin(.textLayout)
        defer { NashiCostParts.end(cost) }
        let text = modifiers.cased(text)
        let key = TextLayoutKey(text, font: font, face: face, proposal: proposal, alignment: alignment,
                                direction: direction, modifiers: modifiers, scale: UIScreen.main.scale)
        return TextCache.value(key, in: \.layouts, holding: key.text.count) {
            madeLayout(text, font: font, face: face, proposal: proposal, alignment: alignment,
                       direction: direction, modifiers: modifiers)
        }
    }

    @MainActor private static func madeLayout(_ text: String, font: UIFont, face: FontFace, proposal: CGSize,
                                              alignment: TextAlignment, direction: LayoutDirection,
                                              modifiers: TextLayoutModifiers) -> TextLayoutResult {
        if modifiers.scaleFactor < 1 { return scaledLayout(text, font: font, face: face, proposal: proposal, alignment: alignment, direction: direction, modifiers: modifiers) }
        let scale = UIScreen.main.scale
        func rounded(_ value: CGFloat) -> CGFloat { (value * scale).rounded(.up) / scale }
        guard !text.isEmpty else { return (CGSize(width: 0, height: 14), [], font, false, []) }
        func widthWithFallback(_ text: String) -> CGFloat {
            let key = TextWidthKey(text: Array(text.utf8), set: TextFaceKey(font: font, face: face))
            return TextCache.value(key, in: \.widths, holding: key.text.count) {
                guard let runs = runs(text, font: font, face: face) else { nashiUnimplemented("Text glyph fallback") }
                return runs.reduce(0) { $0 + Text.advance(of: $1, asked: face, font: font) }
            }
        }
        func width(_ line: String) -> CGFloat {
            let segments = line.split(separator: "\t", omittingEmptySubsequences: false)
            var advance: CGFloat = 0
            for (index, segment) in segments.enumerated() {
                if index > 0 { advance = (advance / 28).rounded(.down) * 28 + 28 }
                advance += widthWithFallback(String(segment))
            }
            return modifiers.kerned(advance, line)
        }
        let limit = proposal.width.isFinite ? max(0, proposal.width) : .greatestFiniteMagnitude
        var widths: [(full: CGFloat, visible: CGFloat)] = []
        var lines: [String] = []
        var rests: [Substring] = []
        func append(_ line: String, rest: Substring) {
            rests.append(rest)
            let visible = String(line.reversed().drop(while: \.isWhitespace).reversed())
            widths.append((width(line), width(visible)))
            lines.append(line)
        }
        for paragraph in text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline) {
            let line = String(paragraph)
            if width(line) <= limit || line.isEmpty {
                append(line, rest: line[...])
                continue
            }
            for part in wrapped(line[...], limit: limit, width: { width(String($0)) }) {
                append(String(part), rest: line[part.startIndex...])
            }
        }
        guard let stack = TextLineStack(font: font, spacing: modifiers.spacing) else { return (.zero, [], font, false, []) }
        let count = modifiers.limited(stack.count(of: widths.count, in: proposal.height))
        let truncated = cutLastLine(of: count, lines: &lines, widths: &widths, rests: rests, mode: modifiers.truncation, limit: limit, width: width)
        let frames = alignedLineFrames(Array(widths.prefix(count)), lineHeight: stack.step,
                                       alignment: alignment, direction: direction)
            .map { CGRect(x: $0.minX, y: rounded($0.minY), width: $0.width, height: rounded(stack.lineHeight)) }
        let boundsWidth = boundedWidth(frames, limit: limit)
        return (CGSize(width: limit == 0 ? 0 : rounded(boundsWidth), height: rounded(modifiers.height(of: count, in: stack, font: font))),
                Array(zip(lines, frames)), font, truncated, widths.prefix(count).map(\.visible))
    }

    @MainActor internal static func image(_ text: String, font: UIFont, face: FontFace, rect: CGRect,
                                          visible: CGRect, color: UIColor, environment: EnvironmentValues,
                                          proposal: CGSize? = nil, modifiers: TextLayoutModifiers = .init()) -> UIImage? {
        picture(text, font: font, face: face, rect: rect, visible: visible, color: color, environment: environment,
                proposal: proposal, modifiers: modifiers).map { UIImage(cgImage: $0.image, scale: $0.scale, orientation: .up) }
    }

    /// The text's pixels, not yet painted: what a character or a line's decoration would trap on traps
    /// here, but no glyph is filled. Decorated text is painted at once.
    @MainActor internal static func picture(_ text: String, font: UIFont, face: FontFace, rect: CGRect,
                                            visible: CGRect, color: UIColor, environment: EnvironmentValues,
                                            proposal: CGSize? = nil, modifiers: TextLayoutModifiers = .init()) -> LazyPicture? {
        guard !text.isEmpty, !visible.isEmpty else { return nil }
        let scale = UIScreen.main.scale
        guard let width = Int(exactly: (visible.width * scale).rounded(.up)),
              let height = Int(exactly: (visible.height * scale).rounded(.up)), width > 0, height > 0 else { return nil }
        let offer = drawingProposal(text, font: font, face: face, proposal: proposal ?? rect.size, size: rect.size,
                                    alignment: environment.multilineTextAlignment, direction: environment.layoutDirection, modifiers: modifiers)
        let layout = layout(text, font: font, face: face, proposal: offer,
                            alignment: environment.multilineTextAlignment, direction: environment.layoutDirection, modifiers: modifiers)
        // By the font asked for, before the one the layout settled on takes its name.
        let key = TextPictureKey(TextLayoutKey(modifiers.cased(text), font: font, face: face, proposal: offer,
                                               alignment: environment.multilineTextAlignment,
                                               direction: environment.layoutDirection, modifiers: modifiers, scale: scale),
                                 rect: rect, visible: visible, color: color.cgColor,
                                 lines: [modifiers.underline, modifiers.strikethrough].map {
                                     TextDecorationKey($0, environment: environment)
                                 })
        let font = layout.font
        let fill = color.cgColor
        // A second wrap can narrow the lines without changing the frame they align in.
        let inset = layout.lines.count > 1 && offer.width == rect.width
            ? max(0, rect.width - layout.size.width)
                * lineAlignmentFraction(environment.multilineTextAlignment, direction: environment.layoutDirection)
            : 0
        let top = CGPoint(x: rect.minX - visible.minX + inset, y: visible.height + (visible.minY - rect.minY))
        let paint: @MainActor (CGContext, Bool) -> Void = { context, filled in
            context.scaleBy(x: scale, y: scale)
            context.setFillColor(fill)
            fillGlyphs(layout.lines, font: font, face: face, origin: top, downward: false, in: context,
                       modifiers: modifiers, filled: filled && fill.alpha > 0) { line, frame, start in
                drawDecorations(modifiers, in: context, font: font, face: face, start: start,
                                width: layout.shownWidths[line], top: rect.minY - visible.minY + frame.minY,
                                height: visible.height, color: color, environment: environment)
                context.setFillColor(fill)
            }
        }
        func bitmap(_ width: Int, _ height: Int) -> CGContext? {
            CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        }
        let whole: @MainActor () -> CGImage = {
            let cost = NashiCostParts.begin(.paintTexts)
            defer { NashiCostParts.end(cost) }
            nashiPaintCounts.add(.texts)
            guard let context = bitmap(width, height) else { nashiUnimplemented("Text") }
            nashiTextPaintings += 1
            paint(context, true)
            guard let image = context.makeImage() else { nashiUnimplemented("Text") }
            return image
        }
        if !modifiers.decorates, let context = bitmap(1, 1) { paint(context, false) }
        let (pixels, overflow) = width.multipliedReportingOverflow(by: height)
        let keptOrPainted: @MainActor () -> CGImage = {
            guard !overflow, pixels <= 1 << 24 else { return whole() }
            let kept = TextCache.value(key, in: \.pictures, holding: pixels * 4) {
                UIImage(cgImage: whole(), scale: scale, orientation: .up)
            }
            guard let image = kept?.cgImage else { nashiUnimplemented("Text") }
            return image
        }
        if modifiers.decorates {
            let image = keptOrPainted()
            return LazyPicture(scale: scale) { image }
        }
        return LazyPicture(scale: scale, keptOrPainted)
    }

    /// Fills the glyphs of a layout's lines. `origin` is the text's top-left corner in the context,
    /// whose y grows up or, `downward`, down. Glyphs that would not show need not be `filled`.
    /// `afterLine` gets each line's index, its frame and where its glyphs begin.
    @MainActor internal static func fillGlyphs(_ lines: [(String, CGRect)], font: UIFont, face: FontFace,
                                                origin: CGPoint, downward: Bool, in context: CGContext,
                                                modifiers: TextLayoutModifiers = .init(), filled: Bool = true,
                                                afterLine: @MainActor (Int, CGRect, CGFloat) -> Void = { _, _, _ in }) {
        let sign: CGFloat = downward ? 1 : -1
        for (row, (line, frame)) in lines.enumerated() {
            let start = origin.x + frame.minX
            var x = start
            let baseline = origin.y + sign * (frame.minY + font.ascender)
            for (index, segment) in line.split(separator: "\t", omittingEmptySubsequences: false).enumerated() {
                if index > 0 { x = start + ((x - start) / 28).rounded(.down) * 28 + 28 }
                guard let runs = runs(String(segment), font: font, face: face) else { nashiUnimplemented("Text glyph fallback") }
                for run in runs where !run.text.isEmpty {
                    context.saveGState()
                    context.translateBy(x: x, y: baseline)
                    let ratio = font.pointSize / CGFloat(run.face.units)
                    context.scaleBy(x: ratio, y: -sign * ratio)
                    let drawn = run.face.spacedOutlines(run.text, spacing: modifiers.kerning / ratio, member: "Text glyph outlines")
                    if filled { nashiFillGlyphOutlines(context, drawn.commands) }
                    context.restoreGState()
                    // What a fallback character advances beyond its own face, beside any kerning.
                    let fallback = Text.advance(of: run, asked: face, font: font)
                        - run.face.measure(run.text, member: "Text glyph outlines").0 * ratio
                    x += drawn.advance * ratio + fallback
                }
            }
            afterLine(row, frame, start)
        }
    }

    /// The width of lines in these frames: a breaking space does not take a text past its proposal
    /// (SwiftUI/TextModifiers/line_limit_wrapping_text, SwiftUI/TextContents/sum_wrapping).
    internal static func boundedWidth(_ frames: [CGRect], limit: CGFloat) -> CGFloat {
        min(frames.map(\.maxX).max() ?? 0, limit)
    }

    internal static func alignedLineFrames(_ widths: [(full: CGFloat, visible: CGFloat)], lineHeight: CGFloat,
                                           alignment: TextAlignment, direction: LayoutDirection) -> [CGRect] {
        let visibleWidth = widths.map { $0.visible }.max() ?? 0
        let fraction = lineAlignmentFraction(alignment, direction: direction)
        return widths.enumerated().map { index, line in
            CGRect(x: (visibleWidth - line.visible) * fraction, y: CGFloat(index) * lineHeight,
                   width: line.full, height: lineHeight)
        }
    }

    private static func lineAlignmentFraction(_ alignment: TextAlignment, direction: LayoutDirection) -> CGFloat {
        switch alignment {
        case .leading: direction == .leftToRight ? 0 : 1
        case .center: 0.5
        case .trailing: direction == .leftToRight ? 1 : 0
        }
    }
}
