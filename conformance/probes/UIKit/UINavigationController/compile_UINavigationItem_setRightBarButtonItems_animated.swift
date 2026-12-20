// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationItem_setRightBarButtonItems_animated(_ r: Recorder) {
    let _: (UINavigationItem, [UIBarButtonItem]?, Bool) -> Void = { $0.setRightBarButtonItems($1, animated: $2) }
    r.record("compiled", true)
}
