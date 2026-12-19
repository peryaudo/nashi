// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_compile_UIViewController_transitionCoordinator(_ r: Recorder) {
    let _: (UIViewController) -> (any UIViewControllerTransitionCoordinator)? = { $0.transitionCoordinator }
    r.record("compiled", true)
}
