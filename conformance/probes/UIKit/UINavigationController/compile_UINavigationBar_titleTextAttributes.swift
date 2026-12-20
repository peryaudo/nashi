// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_titleTextAttributes(_ r: Recorder) {
    let _: (UINavigationBar) -> [NSAttributedString.Key : Any]? = { $0.titleTextAttributes }
    let _: (UINavigationBar, [NSAttributedString.Key : Any]?) -> Void = { $0.titleTextAttributes = $1 }
    r.record("compiled", true)
}
