// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_animationDuration(_ r: Recorder) {
    let _: (UIImageView) -> TimeInterval = { $0.animationDuration }
    let _: (UIImageView, TimeInterval) -> Void = { $0.animationDuration = $1 }
    r.record("compiled", true)
}
