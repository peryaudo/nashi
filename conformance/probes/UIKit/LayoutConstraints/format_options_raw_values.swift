// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_format_options_raw_values(_ r: Recorder) {
    let cases: [(String, NSLayoutConstraint.FormatOptions)] = [
        ("alignAllLeft", .alignAllLeft), ("alignAllRight", .alignAllRight), ("alignAllTop", .alignAllTop),
        ("alignAllBottom", .alignAllBottom), ("alignAllLeading", .alignAllLeading),
        ("alignAllTrailing", .alignAllTrailing), ("alignAllCenterX", .alignAllCenterX),
        ("alignAllCenterY", .alignAllCenterY), ("alignAllLastBaseline", .alignAllLastBaseline),
        ("alignAllFirstBaseline", .alignAllFirstBaseline), ("alignmentMask", .alignmentMask),
        ("directionLeadingToTrailing", .directionLeadingToTrailing),
        ("directionLeftToRight", .directionLeftToRight), ("directionRightToLeft", .directionRightToLeft),
        ("directionMask", .directionMask), ("spacingBaselineToBaseline", .spacingBaselineToBaseline),
        ("spacingMask", .spacingMask)
    ]
    for (name, value) in cases { r.record(name, value.rawValue) }
    let empty: NSLayoutConstraint.FormatOptions = []
    r.record("empty", empty.rawValue)
    r.record("union", NSLayoutConstraint.FormatOptions([.alignAllTop, .alignAllBottom]).rawValue)
}
