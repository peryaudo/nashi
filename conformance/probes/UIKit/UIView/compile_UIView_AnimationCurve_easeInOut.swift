// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_AnimationCurve_easeInOut(_ r: Recorder) {
    let _: UIView.AnimationCurve = UIView.AnimationCurve.easeInOut
    r.record("compiled", true)
}
