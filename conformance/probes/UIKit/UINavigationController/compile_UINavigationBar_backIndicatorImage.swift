// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_backIndicatorImage(_ r: Recorder) {
    let _: (UINavigationBar) -> UIImage? = { $0.backIndicatorImage }
    let _: (UINavigationBar, UIImage?) -> Void = { $0.backIndicatorImage = $1 }
    r.record("compiled", true)
}
