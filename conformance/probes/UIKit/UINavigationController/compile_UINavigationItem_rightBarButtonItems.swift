// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_rightBarButtonItems(_ r: Recorder) {
    let _: (UINavigationItem) -> [UIBarButtonItem]? = { $0.rightBarButtonItems }
    let _: (UINavigationItem, [UIBarButtonItem]?) -> Void = { $0.rightBarButtonItems = $1 }
    r.record("compiled", true)
}
