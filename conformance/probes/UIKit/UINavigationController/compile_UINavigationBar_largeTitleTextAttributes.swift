// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_largeTitleTextAttributes(_ r: Recorder) {
    let _: (UINavigationBar) -> [NSAttributedString.Key : Any]? = { $0.largeTitleTextAttributes }
    let _: (UINavigationBar, [NSAttributedString.Key : Any]?) -> Void = { $0.largeTitleTextAttributes = $1 }
    r.record("compiled", true)
}
