// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_tabBarController(_ r: Recorder) {
    let _: (UIViewController) -> UITabBarController? = { $0.tabBarController }
    r.record("compiled", true)
}
