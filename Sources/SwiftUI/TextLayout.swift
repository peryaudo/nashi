// SPDX-License-Identifier: Apache-2.0

import Foundation
import UIKit
import CoreGraphics
internal import NashiFontBackend

internal import NashiRuntime

@_silgen_name("_NashiFillGlyphOutlines")
private func nashiFillGlyphOutlines(_ context: CGContext, _ commands: [(UInt8, [CGPoint])])

@_silgen_name("_NashiPreferredFont")
private func nashiPreferredFont(forTextStyle style: UIFont.TextStyle, category: Int) -> UIFont

extension Font {
    private static var styles: [String: UIFont.TextStyle] {
        [
            "largeTitle": .largeTitle, "title": .title1, "title2": .title2, "title3": .title3,
            "headline": .headline, "body": .body, "subheadline": .subheadline,
            "callout": .callout, "footnote": .footnote, "caption": .caption1, "caption2": .caption2
        ]
    }

    /// The point size and weight a symbol image takes from this font (UIKit/SymbolLookup, U8).
    internal func symbolAttributes(_ sizeCategory: ContentSizeCategory) -> (CGFloat, UIImage.SymbolWeight) {
        let size = fixedSize ?? nashiPreferredFont(forTextStyle: Self.styles[name]!,
                                                   category: ContentSizeCategory.allCases.firstIndex(of: sizeCategory)!).pointSize
        let weights: [Weight: UIImage.SymbolWeight] = [
            .ultraLight: .ultraLight, .thin: .thin, .light: .light, .regular: .regular, .medium: .medium,
            .semibold: .semibold, .bold: .bold, .heavy: .heavy, .black: .black
        ]
        if let explicitWeight { return (size, weights[explicitWeight]!) }
        if emphasis { return (size, .bold) }
        return (size, fixedSize == nil && name == "headline" ? .semibold : .regular)
    }
}

/// Whether the view is in an item of a navigation bar under the dark style.
internal enum DarkBarItemKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// A dynamic color as it looks in this environment's color scheme.
    internal func resolved(_ color: UIColor) -> UIColor {
        color.resolvedColor(with: UITraitCollection(userInterfaceStyle: colorScheme == .dark ? .dark : .light))
    }

    /// The color of content drawn in its own style over the environment's, else in the level its place gives.
    internal func foregroundColor(own: ForegroundPaint? = nil) -> UIColor {
        let outer = foregroundPaint
        // A text's own second level of a color around it is not observed.
        if case let .level(level)? = own, level > 0, let outer, outer.isColor {
            nashiUnimplemented("ShapeStyle.secondary of a color")
        }
        switch own?.over(outer) ?? outer ?? .level(0) {
        case let .color(color): return resolved(color.uiColor)
        case .gradient: nashiUnimplemented("View.foregroundStyle(_:)")
        case let .faded(color, level): return faded(foregroundColor(own: color), level: level)
        case let .level(level):
            // A list's header starts one label level below other content.
            // A dark bar's label is a little short of white (SwiftUI/SystemFont/dark_navigation_bar_points).
            let label = self[DarkBarItemKey.self] ? UIColor(white: 243.0 / 255, alpha: 1) : .label
            return levelColor(level + (self[ListHeaderKey.self] ? 1 : 0), label: label)
        }
    }
}

extension Text {
    internal func resolvedContent(in environment: EnvironmentValues) -> String {
        if var resource {
            resource.locale = environment.locale
            return String(localized: resource)
        }
        guard let localized else { return content }
        let resource = LocalizedStringResource(String.LocalizationValue(localized.key), table: table,
                                               locale: environment.locale, bundle: bundle ?? .main)
        let translated = String(localized: resource)
        let format = translated.isEmpty ? localized.key : translated
        guard !localized.arguments.isEmpty else { return format }
        return String(format: format, locale: environment.locale, arguments: localized.arguments)
    }

    internal func resolvedFont(in environment: EnvironmentValues) -> (font: UIFont, face: FontFace) {
        let font = (selectedFont ?? environment.font) ?? (environment[ListHeaderKey.self] ? .headline : .body)
        return styling.over(environment.textStyling).applied(to: font, weight: weight).resolved(environment.sizeCategory)
    }

    @MainActor internal static func measure(_ text: String, font: UIFont, face: FontFace, proposal: CGSize,
                                            alignment: TextAlignment, direction: LayoutDirection) -> CGSize {
        layout(text, font: font, face: face, proposal: proposal, alignment: alignment, direction: direction).size
    }

    // A named face falls back to the system font's Latin face, then both to its cascade.
    private static func runs(_ text: String, font: UIFont, face: FontFace) -> [(face: FontFace, text: String)]? {
        let bold = font.fontDescriptor.symbolicTraits.contains(.traitBold)
        return face.runs(text, then: [{ bold ? SystemFontFaces.bold : SystemFontFaces.regular }]
                         + SystemFontFaces.cascade(bold: bold)) {
            [$0.precomposedStringWithCanonicalMapping, $0.decomposedStringWithCanonicalMapping]
        }
    }

    @MainActor static func layout(_ text: String, font: UIFont, face: FontFace, proposal: CGSize,
                                          alignment: TextAlignment, direction: LayoutDirection) -> (size: CGSize, lines: [(String, CGRect)]) {
        let scale = UIScreen.main.scale
        func rounded(_ value: CGFloat) -> CGFloat { (value * scale).rounded(.up) / scale }
        guard !text.isEmpty else { return (CGSize(width: 0, height: 14), []) }
        func advance(_ text: String, in face: FontFace) -> CGFloat {
            face.measure(text, member: "Text glyph measurement").0 * font.pointSize / CGFloat(face.units)
        }
        func widthWithFallback(_ text: String) -> CGFloat {
            guard let runs = runs(text, font: font, face: face) else { nashiUnimplemented("Text glyph fallback") }
            return runs.reduce(0) { $0 + advance($1.text, in: $1.face) }
        }
        func width(_ line: String) -> CGFloat {
            let segments = line.split(separator: "\t", omittingEmptySubsequences: false)
            var advance: CGFloat = 0
            for (index, segment) in segments.enumerated() {
                if index > 0 { advance = (advance / 28).rounded(.down) * 28 + 28 }
                advance += widthWithFallback(String(segment))
            }
            return advance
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
            var remaining = line[...]
            var wrapped: [Substring] = []
            while !remaining.isEmpty {
                var end = remaining.startIndex
                var opportunity: String.Index?
                while end < remaining.endIndex {
                    let next = remaining.index(after: end)
                    let char = remaining[end]
                    let candidate = String(remaining[..<next])
                    if width(candidate) > limit && !char.isWhitespace { break }
                    end = next
                    if char.isWhitespace || char == "-" { opportunity = end }
                }
                if end < remaining.endIndex, let opportunity { end = opportunity }
                if end == remaining.startIndex { end = remaining.index(after: end) }
                wrapped.append(remaining[..<end])
                remaining = remaining[end...]
            }
            // A short final word can share the last line with the preceding word.
            if wrapped.count >= 2, let last = wrapped.last, !last.contains(where: \.isWhitespace) {
                let previous = wrapped[wrapped.count - 2]
                let words = previous.split(whereSeparator: \.isWhitespace)
                if words.count >= 2, let word = words.last,
                   width(String(last)) < width(String(word)),
                   width(String(line[word.startIndex..<last.endIndex])) <= limit {
                    wrapped[wrapped.count - 2] = previous[..<word.startIndex]
                    wrapped[wrapped.count - 1] = line[word.startIndex..<last.endIndex]
                }
            }
            for part in wrapped { append(String(part), rest: line[part.startIndex...]) }
        }
        guard let stack = TextLineStack(font: font) else { return (.zero, []) }
        let count = stack.count(of: widths.count, in: proposal.height)
        let truncated = cutLastLine(of: count, lines: &lines, widths: &widths, rests: rests, limit: limit, width: width)
        let frames = alignedLineFrames(Array(widths.prefix(count)), lineHeight: stack.step,
                                       alignment: alignment, direction: direction)
            .map { CGRect(x: $0.minX, y: rounded($0.minY), width: $0.width, height: rounded(stack.lineHeight)) }
        // A breaking space does not take a cut text past its proposal.
        let boundsWidth = min(frames.map(\.maxX).max() ?? 0, truncated ? limit : .greatestFiniteMagnitude)
        return (CGSize(width: limit == 0 ? 0 : rounded(boundsWidth), height: rounded(stack.height(of: count))), Array(zip(lines, frames)))
    }

    @MainActor internal static func image(_ text: String, font: UIFont, face: FontFace, rect: CGRect,
                                          visible: CGRect, color: UIColor, environment: EnvironmentValues) -> UIImage? {
        guard !text.isEmpty, !visible.isEmpty else { return nil }
        let scale = UIScreen.main.scale
        guard let width = Int(exactly: (visible.width * scale).rounded(.up)),
              let height = Int(exactly: (visible.height * scale).rounded(.up)),
              let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        let layout = layout(text, font: font, face: face, proposal: rect.size,
                            alignment: environment.multilineTextAlignment, direction: environment.layoutDirection)
        context.scaleBy(x: scale, y: scale)
        context.setFillColor(color.cgColor)
        for (line, frame) in layout.lines {
            let start = rect.minX - visible.minX + frame.minX
            var x = start
            let baseline = visible.height + (visible.minY - rect.minY) - frame.minY - font.ascender
            for (index, segment) in line.split(separator: "\t", omittingEmptySubsequences: false).enumerated() {
                if index > 0 { x = start + ((x - start) / 28).rounded(.down) * 28 + 28 }
                guard let runs = runs(String(segment), font: font, face: face) else { nashiUnimplemented("Text glyph fallback") }
                for run in runs where !run.text.isEmpty {
                    context.saveGState()
                    context.translateBy(x: x, y: baseline)
                    let ratio = font.pointSize / CGFloat(run.face.units)
                    context.scaleBy(x: ratio, y: ratio)
                    nashiFillGlyphOutlines(context, run.face.outlines(run.text))
                    context.restoreGState()
                    x += run.face.measure(run.text, member: "Text glyph outlines").0 * ratio
                }
            }
        }
        guard let image = context.makeImage() else { return nil }
        return UIImage(cgImage: image, scale: scale, orientation: .up)
    }

    internal static func alignedLineFrames(_ widths: [(full: CGFloat, visible: CGFloat)], lineHeight: CGFloat,
                                           alignment: TextAlignment, direction: LayoutDirection) -> [CGRect] {
        let visibleWidth = widths.map { $0.visible }.max() ?? 0
        let fraction: CGFloat
        switch alignment {
        case .leading: fraction = direction == .leftToRight ? 0 : 1
        case .center: fraction = 0.5
        case .trailing: fraction = direction == .leftToRight ? 1 : 0
        }
        return widths.enumerated().map { index, line in
            CGRect(x: (visibleWidth - line.visible) * fraction, y: CGFloat(index) * lineHeight,
                   width: line.full, height: lineHeight)
        }
    }
}
