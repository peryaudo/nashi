// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_evening_coastal_breeze(_ r: Recorder) {
    let font = UIFont.preferredFont(forTextStyle: .caption2)
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map { Double($0) })
    r.record("equal", font == UIFont.preferredFont(forTextStyle: .caption2, compatibleWith: nil))
}
