// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_type_UIView_AnimationCurve(_ r: Recorder) {
    let _: UIView.AnimationCurve.Type = UIView.AnimationCurve.self
    r.record("compiled", true)
}
