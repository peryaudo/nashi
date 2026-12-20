// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_vertical_metrics_body(_ r: Recorder) {
    let font = UIFont.preferredFont(forTextStyle: .body)
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight].map { Double($0) })
}
