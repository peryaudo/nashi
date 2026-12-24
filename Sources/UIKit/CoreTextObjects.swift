// SPDX-License-Identifier: Apache-2.0

// Core Text takes a UIFont where it takes a CTFont, and a UIColor where it takes a CGColor
// (docs/spec/CoreText/StringAttributes.md). Every initializer of either class reads this once.
internal import NashiFontBackend

internal let servesCoreText: Void = {
    HostTextObjects.font = { value in
        // A system font's fallback faces and what a descriptor adds are not carried over.
        guard let font = value as? UIFont, !font.isSystem, font.adjustment == UIFont.Adjustment() else { return nil }
        return (font.face, font.size)
    }
    HostTextObjects.color = { ($0 as? UIColor)?.cgColor }
}()
