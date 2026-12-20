// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_titleView(_ r: Recorder) {
    let _: (UINavigationItem) -> UIView? = { $0.titleView }
    let _: (UINavigationItem, UIView?) -> Void = { $0.titleView = $1 }
    r.record("compiled", true)
}
