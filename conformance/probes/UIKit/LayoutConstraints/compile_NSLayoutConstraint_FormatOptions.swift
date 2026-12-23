// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_compile_NSLayoutConstraint_FormatOptions(_ r: Recorder) {
    let options: [NSLayoutConstraint.FormatOptions] = [
        .alignAllLeft, .alignAllRight, .alignAllTop, .alignAllBottom, .alignAllLeading, .alignAllTrailing,
        .alignAllCenterX, .alignAllCenterY, .alignAllLastBaseline, .alignAllFirstBaseline, .alignmentMask,
        .directionLeadingToTrailing, .directionLeftToRight, .directionRightToLeft, .directionMask,
        .spacingBaselineToBaseline, .spacingMask
    ]
    _ = { (raw: UInt) -> UInt in NSLayoutConstraint.FormatOptions(rawValue: raw).rawValue }
    let _: [UInt] = options.map { $0.rawValue }
    r.record("compiled", true)
}
