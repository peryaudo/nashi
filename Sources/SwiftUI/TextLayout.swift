// SPDX-License-Identifier: Apache-2.0

import Foundation
import UIKit
import CoreGraphics

// Font and localization resolution are deferred until the view is placed in its environment.
extension Font {
    internal func resolved() -> UIFont {
        let styles: [String: UIFont.TextStyle] = [
            "largeTitle": .largeTitle, "title": .title1, "title2": .title2, "title3": .title3,
            "headline": .headline, "body": .body, "subheadline": .subheadline,
            "callout": .callout, "footnote": .footnote, "caption": .caption1, "caption2": .caption2
        ]
        let base: UIFont
        if let fixedSize {
            base = UIFont(name: name, size: fixedSize) ?? UIFont.systemFont(ofSize: fixedSize)
        } else {
            base = UIFont.preferredFont(forTextStyle: styles[name]!)
        }
        if fixedSize != nil {
            if emphasis || explicitWeight == .bold || explicitWeight == .semibold,
               let descriptor = base.fontDescriptor.withSymbolicTraits(.traitBold) {
                return UIFont(descriptor: descriptor, size: base.pointSize)
            }
            return base
        }
        if let explicitWeight {
            let weights: [Weight: UIFont.Weight] = [.light: .light, .regular: .regular, .semibold: .semibold, .bold: .bold]
            return UIFont.systemFont(ofSize: base.pointSize, weight: weights[explicitWeight]!)
        }
        if emphasis, let descriptor = base.fontDescriptor.withSymbolicTraits(.traitBold) {
            return UIFont(descriptor: descriptor, size: base.pointSize)
        }
        return base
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

    internal func resolvedFont(in environment: EnvironmentValues) -> UIFont {
        var font = (selectedFont ?? environment.font) ?? .body
        if emphasis { font = font.bold() }
        if let weight { font = font.weight(weight) }
        return font.resolved()
    }

    @MainActor internal static func measure(_ text: String, font: UIFont, proposal: CGSize,
                                            alignment: TextAlignment, direction: LayoutDirection) -> CGSize {
        let scale = UIScreen.main.scale
        func rounded(_ value: CGFloat) -> CGFloat { (value * scale).rounded(.up) / scale }
        guard !text.isEmpty else { return CGSize(width: 0, height: 14) }
        func width(_ line: String) -> CGFloat {
            let segments = line.split(separator: "\t", omittingEmptySubsequences: false)
            var advance: CGFloat = 0
            for (index, segment) in segments.enumerated() {
                if index > 0 { advance = (advance / 28).rounded(.down) * 28 + 28 }
                advance += (String(segment) as NSString).size(withAttributes: [.font: font]).width
            }
            return advance
        }
        let limit = proposal.width.isFinite ? max(0, proposal.width) : .greatestFiniteMagnitude
        var widths: [(full: CGFloat, visible: CGFloat)] = []
        func append(_ line: String) {
            let visible = String(line.reversed().drop(while: \.isWhitespace).reversed())
            widths.append((width(line), width(visible)))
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
        guard lineHeight.isFinite, lineHeight > 0 else { return .zero }
        let count: Int
        if proposal.height.isFinite {
            let fitted = min(CGFloat(widths.count), max(0, proposal.height / lineHeight))
            count = min(widths.count, max(1, Int(fitted)))
        } else {
            count = widths.count
        }
        let visibleWidth = widths.prefix(count).map { $0.visible }.max() ?? 0
        let fraction: CGFloat
        switch alignment {
        case .leading: fraction = direction == .leftToRight ? 0 : 1
        case .center: fraction = 0.5
        case .trailing: fraction = direction == .leftToRight ? 1 : 0
        }
        let lineFrames = widths.prefix(count).enumerated().map { index, line in
            CGRect(x: (visibleWidth - line.visible) * fraction, y: CGFloat(index) * lineHeight,
                   width: line.full, height: lineHeight)
        }
        let boundsWidth = lineFrames.map(\.maxX).max() ?? 0
        return CGSize(width: limit == 0 ? 0 : rounded(boundsWidth), height: CGFloat(count) * lineHeight)
    }
}
