// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_AnimationTransition_curlUp(_ r: Recorder) {
    let _: UIView.AnimationTransition = UIView.AnimationTransition.curlUp
    r.record("compiled", true)
}
