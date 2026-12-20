// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_autumn_forest_road(_ r: Recorder) {
    let font = UIFont.preferredFont(forTextStyle: .subheadline)
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map { Double($0) })
    r.record("equal", font == UIFont.preferredFont(forTextStyle: .subheadline, compatibleWith: nil))
}
