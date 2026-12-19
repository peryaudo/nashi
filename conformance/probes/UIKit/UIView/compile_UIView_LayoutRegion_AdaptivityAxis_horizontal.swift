// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_LayoutRegion_AdaptivityAxis_horizontal(_ r: Recorder) {
    let _: UIView.LayoutRegion.AdaptivityAxis = UIView.LayoutRegion.AdaptivityAxis.horizontal
    r.record("compiled", true)
}
