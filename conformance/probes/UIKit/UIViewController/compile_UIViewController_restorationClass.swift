// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_restorationClass(_ r: Recorder) {
    let _: (UIViewController) -> (any UIViewControllerRestoration.Type)? = { $0.restorationClass }
    let _: (UIViewController, (any UIViewControllerRestoration.Type)?) -> Void = { $0.restorationClass = $1 }
    r.record("compiled", true)
}
