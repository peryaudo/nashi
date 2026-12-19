// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_AnimationTransition_curlDown(_ r: Recorder) {
    let _: UIView.AnimationTransition = UIView.AnimationTransition.curlDown
    r.record("compiled", true)
}
