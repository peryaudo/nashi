// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_inheritedAnimationDuration(_ r: Recorder) {
    let _: TimeInterval = UIView.inheritedAnimationDuration
    r.record("compiled", true)
}
