// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_preferred_extraLargeTitle(_ r: Recorder) {
    let font = UIFont.preferredFont(forTextStyle: .extraLargeTitle)
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map { Double($0) })
}
