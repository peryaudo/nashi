// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_weighted_vertical_regular_15(_ r: Recorder) {
    let font = UIFont.systemFont(ofSize: 15, weight: .regular)
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight].map { Double($0) })
}
