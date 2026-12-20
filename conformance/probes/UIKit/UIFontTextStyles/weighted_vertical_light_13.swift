// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_weighted_vertical_light_13(_ r: Recorder) {
    let font = UIFont.systemFont(ofSize: 13, weight: .light)
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight].map { Double($0) })
}
