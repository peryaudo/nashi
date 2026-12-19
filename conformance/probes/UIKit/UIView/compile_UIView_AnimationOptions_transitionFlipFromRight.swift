// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_AnimationOptions_transitionFlipFromRight(_ r: Recorder) {
    let _: UIView.AnimationOptions = UIView.AnimationOptions.transitionFlipFromRight
    r.record("compiled", true)
}
