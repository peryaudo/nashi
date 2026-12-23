// SPDX-License-Identifier: Apache-2.0

import Foundation
import UIKit
import CoreGraphics
internal import NashiFontBackend

// The app's own fonts (docs/spec/UIKit/AppFonts.md), whose paths Foundation reads.
@_silgen_name("_NashiAppFontPaths")
private func nashiAppFontPaths() -> [String]
private var fontRegistry: FontRegistry { .shared(appFonts: nashiAppFontPaths) }
internal import NashiRuntime

@_silgen_name("_NashiFillGlyphOutlines")
private func nashiFillGlyphOutlines(_ context: CGContext, _ commands: [(UInt8, [CGPoint])])

@_silgen_name("_NashiPreferredFont")
private func nashiPreferredFont(forTextStyle style: UIFont.TextStyle, category: Int) -> UIFont

// Font and localization resolution are deferred until the view is placed in its environment.
extension Font {
    private func resolvedUIFont(_ sizeCategory: ContentSizeCategory) -> UIFont {
        let styles: [String: UIFont.TextStyle] = [
            "largeTitle": .largeTitle, "title": .title1, "title2": .title2, "title3": .title3,
            "headline": .headline, "body": .body, "subheadline": .subheadline,
            "callout": .callout, "footnote": .footnote, "caption": .caption1, "caption2": .caption2
        ]
        let weights: [Weight: UIFont.Weight] = [.light: .light, .regular: .regular, .semibold: .semibold, .bold: .bold]
        if isSystem, let fixedSize {
            return UIFont.systemFont(ofSize: fixedSize, weight: weights[explicitWeight ?? (emphasis ? .bold : .regular)]!)
        }
        let base: UIFont
        if let fixedSize {
            base = UIFont(name: name, size: fixedSize) ?? UIFont.systemFont(ofSize: fixedSize)
        } else {
            base = nashiPreferredFont(forTextStyle: styles[name]!,
                                      category: ContentSizeCategory.allCases.firstIndex(of: sizeCategory)!)
        }
        if fixedSize != nil {
            if emphasis || explicitWeight == .bold || explicitWeight == .semibold {
                return bold(base)
            }
            return base
        }
        if let explicitWeight {
            return UIFont.systemFont(ofSize: base.pointSize, weight: weights[explicitWeight]!)
        }
        if emphasis, let descriptor = base.fontDescriptor.withSymbolicTraits(.traitBold) {
            return UIFont(descriptor: descriptor, size: base.pointSize)
        }
        return base
    }

    // A descriptor traps when a family has several bold faces, since which one iOS takes is not observed.
    // Text renders all the same, in the first of them by PostScript name.
    private func bold(_ base: UIFont) -> UIFont {
        guard fontRegistry.lookup(name) != nil, let face = fontRegistry.lookup(base.fontName) else {
            guard let descriptor = base.fontDescriptor.withSymbolicTraits(.traitBold) else { return base }
            return UIFont(descriptor: descriptor, size: base.pointSize)
        }
        let subfamily = face.subfamily.lowercased()
        if subfamily.contains("bold") && !subfamily.contains("italic") { return base }
        guard let variant = fontRegistry.variants(of: face, bold: true, italic: false).first else { return base }
        return UIFont(name: variant.postScript, size: base.pointSize) ?? base
    }

    internal func resolved(_ sizeCategory: ContentSizeCategory = .large) -> (font: UIFont, face: FontFace) {
        let font = resolvedUIFont(sizeCategory)
        if !isSystem, fixedSize != nil, fontRegistry.lookup(name) != nil,
           let face = fontRegistry.lookup(font.fontName) {
            return (font, face)
        }
        let bold = font.fontDescriptor.symbolicTraits.contains(.traitBold)
        return (font, bold ? SystemFontFaces.bold : SystemFontFaces.regular)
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
        switch own?.over(outer) ?? outer ?? .level(0) {
        case .red: return resolved(.systemRed)
        case let .fixed(color): return resolved(color)
        case let .level(level):
            // A list's header starts one label level below other content.
            // A dark bar's label is a little short of white (SwiftUI/SystemFont/dark_navigation_bar_points).
            let label = self[DarkBarItemKey.self] ? UIColor(white: 243.0 / 255, alpha: 1) : .label
            let levels: [UIColor] = [label, .secondaryLabel, .tertiaryLabel]
            return resolved(levels[level + (self[ListHeaderKey.self] ? 1 : 0)])
        }
    }
}

extension Text {
    internal func resolvedContent(in environment: EnvironmentValues) -> String {
        guard let localized else { return content }
        let resource = LocalizedStringResource(String.LocalizationValue(localized.key), table: table,
                                               locale: environment.locale, bundle: bundle ?? .main)
        let translated = String(localized: resource)
        let format = translated.isEmpty ? localized.key : translated
        guard !localized.arguments.isEmpty else { return format }
        return String(format: format, locale: environment.locale, arguments: localized.arguments)
    }

    internal func resolvedFont(in environment: EnvironmentValues) -> (font: UIFont, face: FontFace) {
        var font = (selectedFont ?? environment.font) ?? (environment[ListHeaderKey.self] ? .headline : .body)
        if emphasis { font = font.bold() }
        if let weight { font = font.weight(weight) }
        return font.resolved(environment.sizeCategory)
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

    @MainActor private static func layout(_ text: String, font: UIFont, face: FontFace, proposal: CGSize,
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
        func append(_ line: String) {
            let visible = String(line.reversed().drop(while: \.isWhitespace).reversed())
            widths.append((width(line), width(visible)))
            lines.append(line)
        }
        for paragraph in text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline) {
            let line = String(paragraph)
            if width(line) <= limit || line.isEmpty {
                append(line)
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
            for line in wrapped { append(String(line)) }
        }
        let lineHeight = rounded(font.lineHeight)
        guard lineHeight.isFinite, lineHeight > 0 else { return (.zero, []) }
        let count: Int
        if proposal.height.isFinite {
            let fitted = min(CGFloat(widths.count), max(0, proposal.height / lineHeight))
            count = min(widths.count, max(1, Int(fitted)))
        } else {
            count = widths.count
        }
        let frames = alignedLineFrames(Array(widths.prefix(count)), lineHeight: lineHeight,
                                       alignment: alignment, direction: direction)
        let boundsWidth = frames.map(\.maxX).max() ?? 0
        return (CGSize(width: limit == 0 ? 0 : rounded(boundsWidth), height: CGFloat(count) * lineHeight), Array(zip(lines, frames)))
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
