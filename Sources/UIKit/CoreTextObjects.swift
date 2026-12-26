// SPDX-License-Identifier: Apache-2.0

// Core Text takes a UIFont where it takes a CTFont, and a UIColor where it takes a CGColor
// (docs/spec/CoreText/StringAttributes.md). Every initializer of either class reads this once.
internal import NashiFontBackend
internal import NashiRuntime

internal let servesCoreText: Void = {
    HostTextObjects.font = { value in
        // A system font's fallback faces and what a descriptor adds are not carried over.
        guard let font = value as? UIFont, !font.isSystem, font.adjustment == UIFont.Adjustment() else { return nil }
        return (font.face, font.size)
    }
    HostTextObjects.color = { ($0 as? UIColor)?.cgColor }
    HostTextObjects.paragraphStyle = { ($0 as? NSParagraphStyle)?.coreTextSettings }
}()

private extension NSParagraphStyle {
    var coreTextSettings: HostParagraphStyle {
        let member = "NSParagraphStyle in Core Text"
        // UIKit's raw alignments of center and right are Core Text's the other way round.
        func raw(_ alignment: NSTextAlignment) -> UInt8 {
            let order: [NSTextAlignment] = [.left, .right, .center, .justified, .natural]
            guard let found = order.firstIndex(of: alignment) else { nashiUnimplemented(member) }
            return UInt8(found)
        }
        guard hyphenationFactor == 0, !usesDefaultHyphenation, textLists.isEmpty,
              let mode = UInt8(exactly: lineBreakMode.rawValue),
              let direction = Int8(exactly: baseWritingDirection.rawValue) else { nashiUnimplemented(member) }
        var settings = HostParagraphStyle()
        settings.alignment = raw(alignment)
        settings.firstLineHeadIndent = firstLineHeadIndent
        settings.headIndent = headIndent
        settings.tailIndent = tailIndent
        settings.tabStops = tabStops.map { tab in
            .init(alignment: raw(tab.alignment), location: tab.location,
                  terminators: (tab.options[.columnTerminators] as? CharacterSet).map { characters in
                      .init { characters.contains($0) }
                  })
        }
        settings.defaultTabInterval = defaultTabInterval
        settings.lineBreakMode = mode
        settings.lineHeightMultiple = lineHeightMultiple
        settings.maximumLineHeight = maximumLineHeight
        settings.minimumLineHeight = minimumLineHeight
        settings.lineSpacingAdjustment = lineSpacing
        settings.paragraphSpacing = paragraphSpacing
        settings.paragraphSpacingBefore = paragraphSpacingBefore
        settings.baseWritingDirection = direction
        return settings
    }
}
