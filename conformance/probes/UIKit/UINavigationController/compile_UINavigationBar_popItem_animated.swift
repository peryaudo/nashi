// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_popItem_animated(_ r: Recorder) {
    let _: (UINavigationBar, Bool) -> UINavigationItem? = { $0.popItem(animated: $1) }
    r.record("compiled", true)
}
