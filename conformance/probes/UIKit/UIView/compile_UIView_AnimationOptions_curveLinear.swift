// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_AnimationOptions_curveLinear(_ r: Recorder) {
    let _: UIView.AnimationOptions = UIView.AnimationOptions.curveLinear
    r.record("compiled", true)
}
