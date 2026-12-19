// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_alignmentRectInsets(_ r: Recorder) {
    let _: (UIView) -> UIEdgeInsets = { $0.alignmentRectInsets }
    r.record("compiled", true)
}
