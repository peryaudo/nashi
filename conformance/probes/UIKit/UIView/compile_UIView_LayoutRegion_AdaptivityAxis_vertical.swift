// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_LayoutRegion_AdaptivityAxis_vertical(_ r: Recorder) {
    let _: UIView.LayoutRegion.AdaptivityAxis = UIView.LayoutRegion.AdaptivityAxis.vertical
    r.record("compiled", true)
}
