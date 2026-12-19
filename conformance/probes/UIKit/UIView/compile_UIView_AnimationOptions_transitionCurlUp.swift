// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_AnimationOptions_transitionCurlUp(_ r: Recorder) {
    let _: UIView.AnimationOptions = UIView.AnimationOptions.transitionCurlUp
    r.record("compiled", true)
}
