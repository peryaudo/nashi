// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_harbor_lantern_reading(_ r: Recorder) {
    let original = UIFont.preferredFont(forTextStyle: .caption2)
    let font = UIFont.systemFont(ofSize: original.pointSize, weight: .light)
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight].map { Double($0) })
}
