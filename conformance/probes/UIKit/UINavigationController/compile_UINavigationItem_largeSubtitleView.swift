// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_largeSubtitleView(_ r: Recorder) {
    let _: (UINavigationItem) -> UIView? = { $0.largeSubtitleView }
    let _: (UINavigationItem, UIView?) -> Void = { $0.largeSubtitleView = $1 }
    r.record("compiled", true)
}
