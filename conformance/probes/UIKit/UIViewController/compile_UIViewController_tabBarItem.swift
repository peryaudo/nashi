// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_tabBarItem(_ r: Recorder) {
    let _: (UIViewController) -> UITabBarItem? = { $0.tabBarItem }
    let _: (UIViewController, UITabBarItem?) -> Void = { $0.tabBarItem = $1 }
    r.record("compiled", true)
}
