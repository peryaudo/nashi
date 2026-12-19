// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_transitioningDelegate(_ r: Recorder) {
    let _: (UIViewController) -> (any UIViewControllerTransitioningDelegate)? = { $0.transitioningDelegate }
    let _: (UIViewController, (any UIViewControllerTransitioningDelegate)?) -> Void = { $0.transitioningDelegate = $1 }
    r.record("compiled", true)
}
