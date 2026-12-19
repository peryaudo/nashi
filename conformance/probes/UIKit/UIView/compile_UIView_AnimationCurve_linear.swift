// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_AnimationCurve_linear(_ r: Recorder) {
    let _: UIView.AnimationCurve = UIView.AnimationCurve.linear
    r.record("compiled", true)
}
