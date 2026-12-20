// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_preferred_resize(_ r: Recorder) {
    let original = UIFont.preferredFont(forTextStyle: .body).withSize(20)
    let font = original.withSize(13)
    let direct = UIFont.preferredFont(forTextStyle: .body).withSize(13)
    r.record("equal", font == direct)
    r.record("original", Double(original.pointSize))
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map { Double($0) })
    r.record("copy", (font.copy() as? UIFont) == font)
}
