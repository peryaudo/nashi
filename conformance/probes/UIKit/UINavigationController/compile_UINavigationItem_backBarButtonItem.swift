// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_backBarButtonItem(_ r: Recorder) {
    let _: (UINavigationItem) -> UIBarButtonItem? = { $0.backBarButtonItem }
    let _: (UINavigationItem, UIBarButtonItem?) -> Void = { $0.backBarButtonItem = $1 }
    r.record("compiled", true)
}
