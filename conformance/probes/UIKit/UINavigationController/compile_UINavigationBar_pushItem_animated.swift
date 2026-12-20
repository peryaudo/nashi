// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_pushItem_animated(_ r: Recorder) {
    let _: (UINavigationBar, UINavigationItem, Bool) -> Void = { $0.pushItem($1, animated: $2) }
    r.record("compiled", true)
}
