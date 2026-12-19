// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_effectiveRadius_corner(_ r: Recorder) {
    let _: (UIView, UIRectCorner) -> CGFloat = { $0.effectiveRadius(corner: $1) }
    r.record("compiled", true)
}
