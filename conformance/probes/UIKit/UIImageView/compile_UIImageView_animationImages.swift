// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_animationImages(_ r: Recorder) {
    let _: (UIImageView) -> [UIImage]? = { $0.animationImages }
    let _: (UIImageView, [UIImage]?) -> Void = { $0.animationImages = $1 }
    r.record("compiled", true)
}
