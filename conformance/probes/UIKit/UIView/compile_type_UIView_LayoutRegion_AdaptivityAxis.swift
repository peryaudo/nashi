// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_type_UIView_LayoutRegion_AdaptivityAxis(_ r: Recorder) {
    let _: UIView.LayoutRegion.AdaptivityAxis.Type = UIView.LayoutRegion.AdaptivityAxis.self
    r.record("compiled", true)
}
