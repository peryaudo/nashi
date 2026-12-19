// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_animationRepeatCount(_ r: Recorder) {
    let _: (UIImageView) -> Int = { $0.animationRepeatCount }
    let _: (UIImageView, Int) -> Void = { $0.animationRepeatCount = $1 }
    r.record("compiled", true)
}
