// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_toolbarItems(_ r: Recorder) {
    let _: (UIViewController) -> [UIBarButtonItem]? = { $0.toolbarItems }
    let _: (UIViewController, [UIBarButtonItem]?) -> Void = { $0.toolbarItems = $1 }
    r.record("compiled", true)
}
