// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_orchard_path_reading(_ r: Recorder) {
    let original = UIFont.preferredFont(forTextStyle: .footnote)
    let font = UIFont.systemFont(ofSize: original.pointSize, weight: .regular)
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight].map { Double($0) })
}
