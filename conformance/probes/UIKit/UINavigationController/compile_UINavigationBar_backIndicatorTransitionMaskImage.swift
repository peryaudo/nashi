// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_backIndicatorTransitionMaskImage(_ r: Recorder) {
    let _: (UINavigationBar) -> UIImage? = { $0.backIndicatorTransitionMaskImage }
    let _: (UINavigationBar, UIImage?) -> Void = { $0.backIndicatorTransitionMaskImage = $1 }
    r.record("compiled", true)
}
