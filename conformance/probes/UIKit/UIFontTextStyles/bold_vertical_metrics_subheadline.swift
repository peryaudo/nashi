// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_bold_vertical_metrics_subheadline(_ r: Recorder) {
    let original = UIFont.preferredFont(forTextStyle: .subheadline)
    guard let descriptor = original.fontDescriptor.withSymbolicTraits(.traitBold) else {
        r.record("available", false)
        return
    }
    r.record("available", true)
    let font = UIFont(descriptor: descriptor, size: 0)
    r.record("bold", font.fontDescriptor.symbolicTraits.contains(.traitBold))
    r.record("metrics", [font.pointSize, font.ascender, font.descender, font.lineHeight].map { Double($0) })
}
