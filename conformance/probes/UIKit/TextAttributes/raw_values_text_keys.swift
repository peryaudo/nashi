// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_raw_values_text_keys(_ r: Recorder) {
    r.record("link", NSAttributedString.Key.link.rawValue)
    r.record("replacementIndex", NSAttributedString.Key.replacementIndex.rawValue)
    r.record("shadow", NSAttributedString.Key.shadow.rawValue)
    r.record("suggestionHighlight", NSAttributedString.Key.suggestionHighlight.rawValue)
    r.record("textEffect", NSAttributedString.Key.textEffect.rawValue)
    r.record("textHighlightColorScheme", NSAttributedString.Key.textHighlightColorScheme.rawValue)
    r.record("textHighlightStyle", NSAttributedString.Key.textHighlightStyle.rawValue)
    r.record("textItemTag", NSAttributedString.Key.textItemTag.rawValue)
    r.record("adaptiveImageGlyph", NSAttributedString.Key.adaptiveImageGlyph.rawValue)
    r.record("attachment", NSAttributedString.Key.attachment.rawValue)
}
