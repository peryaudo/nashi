// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_items(_ r: Recorder) {
    let _: (UINavigationBar) -> [UINavigationItem]? = { $0.items }
    let _: (UINavigationBar, [UINavigationItem]?) -> Void = { $0.items = $1 }
    r.record("compiled", true)
}
